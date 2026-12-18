# Distribution review · v1.1 and v1.2

This kit distributes a template and a local builder. A public GitHub release alone does not establish permission to mirror a binary. See [GitHub’s licensing guidance](https://docs.github.com/en/repositories/managing-your-repositorys-settings-and-features/customizing-your-repository/licensing-a-repository). This inventory reports the evidence used for packaging. It is not legal advice.

## Bundled components

- Modified [WhateverXe 0.8.7](https://github.com/b00t0x/WhateverXe/tree/0.8.7) and [AMFIAnchorInjector 0.1.2](https://github.com/b00t0x/AMFIAnchor/tree/0.1.2/Injectors) have BSD notices alongside this document. The injector configures a trust anchor. Review it before use.
- UTBMap is a generated USB configuration. Credit to [USBToolBox](https://github.com/USBToolBox/tool). Its tool license is included.
- EC, PLUG-ALT, RTCAWAC and USBX have [SSDTTime](https://github.com/corpnewt/SSDTTime) template identifiers. The MIT notice is included. PNLF, GPI0 and discrete-GPU control have accompanying ASL source. GPI0 and dGPU have new table headers and matching executable AML payloads.

## Why the complete archive is not mirrored

- [SimpleHDA v1.0.3 NOTICE](https://github.com/laobamac/SimpleHDA/blob/v1.0.3/NOTICE.md) reserves rights and identifies proprietary AppleHDA, OSvKernDSPLib and vecLib components. No permission to republish those binaries was established. Audio is opt-in, directly from the publisher for authorized users.
- [OpenCorePkg](https://github.com/acidanthera/OpenCorePkg) and various Acidanthera plugins use permissive licenses with notice requirements. Other projects including [VoodooI2C](https://github.com/VoodooI2C/VoodooI2C), [BrcmPatchRAM](https://github.com/acidanthera/BrcmPatchRAM), [ForbiddenItlwm](https://github.com/retropineaple/ForbiddenItlwm) and [IntelBluetoothFirmware](https://github.com/lshbluesky/IntelBluetoothFirmware) have GPL terms. Binary distribution can require corresponding source and additional notices. Firmware may have separate conditions.
- No blanket redistribution grant was verified for all remaining binaries, including USBToolBox.kext and ECEnabler. See [components](COMPONENTS.md) and [exact download URLs](sources.json). The builder obtains archives directly, checks hashes, extracts selected files and creates a local VoodooI2C property list for PCI ID 51E8.
- No macOS image or graphics system package is provided. [Apple’s Tahoe license](https://www.apple.com/legal/sla/docs/macOSTahoe.pdf) restricts installation to Apple-branded hardware. A successful local build does not grant rights to install or redistribute its contents.
