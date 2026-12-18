"""Read-only path and identity checks for a staged EFI."""
import pathlib, plistlib, sys
if len(sys.argv) != 2:
    sys.exit('Usage: python3 check.py /path/to/EFI')
root = pathlib.Path(sys.argv[1])
oc = root/'OC'
cfg = plistlib.loads((oc/'config.plist').read_bytes())
paths = [root/'BOOT/BOOTx64.efi', oc/'OpenCore.efi']
for section, group, folder in [('ACPI','Add','ACPI'), ('UEFI','Drivers','Drivers'), ('Misc','Tools','Tools')]:
    for item in cfg[section][group]:
        if item['Enabled']:
            paths.append(oc/folder/item['Path'])
for kext in cfg['Kernel']['Add']:
    if kext['Enabled']:
        for key in ['PlistPath', 'ExecutablePath']:
            if kext[key]:
                paths.append(oc/'Kexts'/kext['BundlePath']/kext[key])
missing = [p for p in paths if not p.is_file()]
for path in missing:
    print('Missing:', path.relative_to(root))
g = cfg['PlatformInfo']['Generic']
blank = [k for k in ('SystemSerialNumber','MLB','SystemUUID','ROM') if not any(g[k])]
for key in blank:
    print('Set your own', key)
print(len(missing), 'missing files,', len(blank), 'unset identity fields')
sys.exit(int(bool(missing or blank)))
