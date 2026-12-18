# OpenCoreLab · HP Victus 15-fa0353tx

[Website & setup guide](https://ibads17.github.io/OpenCoreLab/) · [Download the EFI builder](https://github.com/IbadS17/OpenCoreLab/releases/download/v1.1/OpenCoreLab-Victus-1.1.zip) · [SHA-256](https://github.com/IbadS17/OpenCoreLab/releases/download/v1.1/OpenCoreLab-Victus-1.1.zip.sha256) · [Component inventory](kit/COMPONENTS.md)

**Use the builder, not the template folder.** Extract the ZIP and follow [the setup guide](kit/README.md). The builder verifies upstream files and writes a new Victus-Tahoe/EFI for Darwin 25.6–25.x. Set your own identity and test on a spare USB. The reference reduces SIP and disables SecureBootModel. Never publish a personalized configuration.

[Visit and download counts](https://ibads17.github.io/OpenCoreLab/#stats) · [Redistribution review](kit/RIGHTS.md)

| Hardware | Reference result |
|---|---|
| Intel Core i7-12650H · UHD 46A3 | OpenCore 1.0.8 on macOS Tahoe 26.7.3 |
| Built-in display | Native brightness slider confirmed. Physical brightness keys unverified |
| AirPlay | Video worked with custom WhateverXe 0.8.7 and Graphics 0.4.6 |
| Bluetooth | Headset audio confirmed |
| iPhone Mirroring | Unable to connect |
| Discrete GPU | Disabled |

The website is static HTML, CSS and SVG in `docs/`. The public configuration in `kit/` was validated with OpenCore 1.0.8. A clean installation from this template has not been tested. Report issues with the model suffix, OS build and reproducible symptoms. Remove identifiers and credentials from logs and screenshots.

Independent community documentation. No affiliation with Apple, HP or Acidanthera. [Apple’s software license](https://www.apple.com/legal/sla/docs/macOSTahoe.pdf) restricts macOS to Apple-branded hardware. No Apple OS image is included. See [WhateverXe license](kit/WhateverXe-LICENSE.txt).
