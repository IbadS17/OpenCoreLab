# Victus 15-fa0353tx · OpenCoreLab 1.1

Build a private test EFI for the i7-12650H, Intel UHD 46A3 and Tahoe 26.7.3 (Darwin 25.6–25.x). This is a single-machine reference. Verify your ACPI paths, USB ports, panel and firmware. The supplied EFI subfolder alone cannot boot.

## Build

1. Extract the entire release ZIP into a new, writable folder. Open a terminal there. Install Python 3.9+ and curl if missing. You need internet access and no administrator privileges. On Windows replace `python3` with `py`.
2. Choose **one** command. Both get the selected components directly from upstream, verify SHA-256 and create **Victus-Tahoe/EFI**. No drive is modified. For a second build, move your existing output first.

| Choice | Command |
|---|---|
| Without SimpleHDA | `python3 build.py` |
| Reference setup including audio, only if authorized under the [applicable terms](https://github.com/laobamac/SimpleHDA/blob/v1.0.3/NOTICE.md) | `python3 build.py --with-audio` |

3. Edit **Victus-Tahoe/EFI/OC/config.plist** using a plist editor. Under PlatformInfo → Generic set your own **SystemSerialNumber, MLB, SystemUUID and six-byte ROM** for MacBookPro16,2. [SMBIOS guidance](https://dortania.github.io/OpenCore-Install-Guide/extras/smbios-support.html). Keep this file private.
4. Run `python3 check.py Victus-Tahoe/EFI` and use [OpenCore 1.0.8](https://github.com/acidanthera/OpenCorePkg/releases/tag/1.0.8) ocvalidate on the generated config. The checker detects missing paths and blank identity fields. Neither test guarantees bootability.
5. Back up the working EFI. Test the generated EFI on a spare USB via HP F9, with the known-good boot drive available. Check brightness, video, touchpad, networking, sleep and restart. If boot fails, remove the USB and use the original drive.

## Important differences

- The builder excludes disabled entries and drivers targeting earlier kernels. The reference graphics stack used modified WhateverXe-Tahoe 0.8.7 with [WhateverXe Graphics 0.4.6](https://github.com/b00t0x/WhateverXe-Graphics/releases), a separate system package. An EFI alone cannot install it.
- The graphics changes address AirPlay decoding. The PNLF table uses UID 19 at _SB.PC00.GFX0. GPU shutdown targets _SB.PC00.PEG1. Verify these against your firmware first.
- The configuration reduces SIP (03080000), disables SecureBootModel, sets Vault Optional and uses AMFI-related extensions and debug arguments. Review the trust and security implications before use.
- [Distribution review](RIGHTS.md) · [Versions](COMPONENTS.md) · [Upstream hashes](sources.json). reference.sha256 covers the original sanitized comparison tree. Expect differences for the generated config, omitted files and regenerated table headers.
- This kit has not been boot-tested on another laptop. Apple’s [macOS license](https://www.apple.com/legal/sla/docs/macOSTahoe.pdf) restricts installation to Apple-branded systems.
