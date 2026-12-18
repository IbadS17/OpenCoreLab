"""Build a fresh staging folder. No EFI mounting, disk operations or telemetry."""
import argparse
import concurrent.futures
import hashlib
import json
from pathlib import Path
import plistlib
import shutil
import subprocess
import tempfile
import zipfile

BASE = Path(__file__).resolve().parent
SOURCES = json.loads((BASE/'sources.json').read_text())
REFERENCE = {line[66:]: line[:64] for line in (BASE/'reference.sha256').read_text().splitlines()}

def digest(data):
    return hashlib.sha256(data).hexdigest()

def fetch(name, temp):
    spec = SOURCES[name]
    archive = temp/name
    print('Fetching', name, flush=True)
    subprocess.run(['curl', '-q', '-fsSL', '--proto', '=https', '--proto-redir', '=https',
                    '--max-time', '180', '--retry', '2', '--output', str(archive), spec['url']], check=True)
    if digest(archive.read_bytes()) != spec['sha256']:
        raise ValueError('Unexpected upstream archive: '+name)
    with zipfile.ZipFile(archive) as z:
        for target, member in spec['paths'].items():
            data = z.read(member)
            if digest(data) != REFERENCE[target]:
                raise ValueError('Unexpected file: '+target)
            write(temp/'EFI',target,data)

def write(root, target, data):
    f = (root/target).resolve()
    if root not in f.parents:
        raise ValueError('Invalid path')
    f.parent.mkdir(parents=True,exist_ok=True)
    with f.open('xb') as out:
        out.write(data)

def build(audio):
    dest = BASE/'Victus-Tahoe'
    if dest.exists():
        raise SystemExit('Victus-Tahoe already exists. Move it before rebuilding.')
    names = [n for n in SOURCES if audio or not n.startswith('SimpleHDA')]
    with tempfile.TemporaryDirectory(dir=str(BASE)) as tmp:
        temp = Path(tmp).resolve()
        efi = temp/'EFI'
        for f in (BASE/'EFI').rglob('*'):
            if f.is_file() and f.suffix in ['.aml','.plist',''] and not f.name.startswith('.'):
                write(efi,str(f.relative_to(BASE/'EFI')),f.read_bytes())
        with concurrent.futures.ThreadPoolExecutor(4) as pool:
            list(pool.map(lambda n: fetch(n,temp), names))
        # Add the Victus Alder Lake I2C controller to the separate OpenCore plist.
        i2c = 'OC/Kexts/VoodooI2C.kext/Contents/'
        stock = (efi/i2c/'Info.plist').read_bytes()
        match = b'0x34e88086&amp;0xFFFCFFFF</string>'
        write(efi,i2c+'Info-Victus-51E8.plist',stock.replace(match,match[:-9]+b' 0x51e88086</string>'))
        cfg = efi/'OC/config.plist'
        c = plistlib.loads(cfg.read_bytes())
        entries = c['Kernel']['Add']
        entries[:] = [k for k in entries if k['Enabled'] and k['MaxKernel'] not in
                      ('24.99.99','25.5.99') and (audio or k['BundlePath']!='SimpleHDA.kext')]
        for k in entries:
            for field in ['PlistPath','ExecutablePath']:
                if k[field] and not (efi/'OC/Kexts'/k['BundlePath']/k[field]).is_file():
                    raise ValueError('Missing dependency: '+k['BundlePath'])
        for f in efi.rglob('*'):
            if not f.is_file():
                continue
            name = f.relative_to(efi).as_posix()
            data = f.read_bytes()
            if name in ['OC/ACPI/SSDT-GPI0.aml','OC/ACPI/SSDT-dGPU-Off.aml']:
                if sum(data)%256 or data[:4]!=b'SSDT':
                    raise ValueError('Invalid table: '+name)
            elif digest(data)!=REFERENCE[name]:
                raise ValueError('Unexpected file: '+name)
        cfg.write_bytes(plistlib.dumps(c,sort_keys=False))
        dest.mkdir()
        efi.rename(dest/'EFI')
    print('Ready for your own identity:',dest/'EFI/OC/config.plist')
    print('Set SystemSerialNumber, MLB, SystemUUID and ROM. Validate and test via a spare USB.')

if __name__=='__main__':
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--with-audio',action='store_true',help='Fetch SimpleHDA 1.0.3 directly from its publisher only if authorized to use its proprietary components.')
    args=parser.parse_args()
    try:
        build(args.with_audio)
    except (OSError,ValueError,subprocess.CalledProcessError,KeyError,zipfile.BadZipFile) as error:
        raise SystemExit('Build stopped. Check your connection and use the unmodified kit. '+str(error))
