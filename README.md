# acc-config

[![Validate](https://github.com/juanmacasado/acc-config/actions/workflows/validate.yml/badge.svg)](https://github.com/juanmacasado/acc-config/actions/workflows/validate.yml)
[![License: GPL-3.0-or-later](https://img.shields.io/badge/license-GPL--3.0--or--later-blue.svg)](LICENSE)

Version-controlled [Advanced Charging Controller (ACC)](https://github.com/seyedehsanhadi/acc) profiles for the **OnePlus 7 (`guacamoleb`)** and the **OnePlus 12 (`waffle`)**, including device-specific fixes, root-cause analyses and the measurements behind them.

The charging policy aims to extend battery lifespan: keep the battery **between 75% and 80%**, limit battery current to **1,250 mA**, and reduce it further as temperature rises.

> [!WARNING]
> These profiles write to charging controls as root and are specific to the exact models, kernels and ACC version listed below. Do not apply them to other devices. Provided without warranty; use at your own risk.

## Status

| | OnePlus 12 | OnePlus 7 |
| --- | --- | --- |
| Model | PJD110 (`waffle`) | GM1901 (`guacamoleb`) |
| ACC version | `v2025.5.18-6.5.1-rc26` | `v2025.5.18-6.5.1-rc26` |
| Limit with everyday charger | ✅ 1,180 mA peak | ✅ Verified at 5 V |
| Limit with OnePlus charger | ✅ 1,013 mA peak, fast charging disabled | ⚠️ [Not guaranteed](docs/oneplus7-oem-charger.md) |
| Stop at 80% | ✅ Verified | ✅ Verified, including on a [USB-PD charger](docs/oneplus7-usb-pd.md) |
| Custom fix | [`op12-fcc.sh`](devices/oneplus12/plugins/op12-fcc.sh) | [`op7-polarity.sh`](devices/oneplus7/plugins/op7-polarity.sh), `mmi_charging_enable` as the [switch](devices/oneplus7/README.md#charging-switch) |

Last reviewed: 2026-12-27.

## Charging policy

Both devices share the same policy:

| Setting | Value | `config.txt` key |
| --- | --- | --- |
| Stop charging | 80% | `capacity`, 4th value |
| Resume charging | 75% | `capacity`, 3rd value |
| Maximum battery current | 1,250 mA | `maxChargingCurrent` |
| Reduced current when warm | 750 mA from 32 °C | `cooldownCurrent`; `temperature`, 1st value |
| Thermal pause | 35 °C | `temperature`, 2nd value |
| Resume after thermal pause | 32 °C | `temperature`, 3rd value |
| Thermal shutdown | 45 °C | `temperature`, 4th value |
| Low-battery shutdown | 5% | `capacity`, 1st value |
| Voltage limit | Disabled | `maxChargingVoltage` (empty) |

The kernel controls that enforce it differ per device. See the [OnePlus 12](devices/oneplus12/README.md) and [OnePlus 7](devices/oneplus7/README.md) notes.

## Repository layout

| Path | Contents |
| --- | --- |
| [`devices/`](devices) | ACC profile, plugins and tools for each device |
| [`docs/oneplus12-current-limit.md`](docs/oneplus12-current-limit.md) | Why the limit was not enforced, and the fix |
| [`docs/oneplus7-oem-charger.md`](docs/oneplus7-oem-charger.md) | Open issue: fast charging on the OnePlus 7 |
| [`docs/oneplus7-current-polarity.md`](docs/oneplus7-current-polarity.md) | Why ACC discarded a working switch, and the fix |
| [`docs/oneplus7-input-suspend.md`](docs/oneplus7-input-suspend.md) | Why charging restarted after reconnecting the cable, and the fix |
| [`docs/oneplus7-usb-pd.md`](docs/oneplus7-usb-pd.md) | Why the 80% cut did not hold on a USB-PD charger, and the fix |
| [`docs/deployment.md`](docs/deployment.md) | Deploy, verify and roll back a profile |
| [`data/`](data) | Raw charging measurements |
| [`scripts/`](scripts) | Device comparison and offline validation |
| [`CHANGELOG.md`](CHANGELOG.md) | Configuration history |

Stored profiles contain settings only. The manual that ACC appends to `config.txt` is stripped, so every diff is a real change.

## Usage

Requirements: `adb`, a rooted device with ACC installed, and USB debugging authorized.

Compare the connected device with the repository:

```bash
scripts/acc-sync.sh diff
```

To record a configuration change:

1. Run `scripts/acc-sync.sh pull` to copy the device state into `devices/`.
2. Review it with `git diff`.
3. Run `scripts/validate.sh`.
4. Describe the change and its reason in [`CHANGELOG.md`](CHANGELOG.md), then commit.

`acc-sync.sh` detects the device model and never writes to the phone. To apply a profile, follow the [deployment guide](docs/deployment.md).

## Related projects

- [Neptune kernel for the OnePlus 7, on Infinity-X](https://github.com/juanmacasado/Neptune_kernel_sm8150_oneplus): Linux 7.3 for this phone.
- [OnePlus 7 Wide AMOLED Gamut](https://github.com/juanmacasado/OnePlus-7-Wide-AMOLED-Gamut): a KernelSU / Magisk module that adds the native gamut of the panel to the color profiles of LineageOS-based ROMs.

## Credits

- [ACC](https://github.com/VR-25/acc) by VR25 and contributors, and the [community fork](https://github.com/seyedehsanhadi/acc) used here, both licensed under GPL-3.0. The profiles and plugins in this repository are written for ACC's configuration format and plugin interface. ACC itself is not distributed here.
- The analyses draw on the published kernel sources from [LineageOS](https://github.com/LineageOS/android_kernel_oneplus_sm8150) and [OnePlus](https://github.com/OnePlusOSS/android_kernel_modules_and_devicetree_oneplus_sm8650). No kernel code is included.

This is an independent project, not affiliated with or endorsed by OnePlus or the ACC developers. Product names belong to their respective owners.

## License

Copyright (C) 2026 juanmacasado. Licensed under the GNU General Public License v3.0 or later. See [LICENSE](LICENSE).
