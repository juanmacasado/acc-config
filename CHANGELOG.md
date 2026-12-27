# Changelog

Configuration changes by date, newest first. The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

## 2026-12-27

### Changed

- **Repository:** same device names, license notes and links as the other projects. The profile of the OnePlus 7 is up to date with the phone again.
- **Both devices:** every setting and plugin compared with the phones. They match, and ACC is still `v2025.5.18-6.5.1-rc26`.

## 2026-12-24

### Changed

- **OnePlus 7:** the charging switch is now only `mmi_charging_enable`. While paused, the phone runs from the cable and the battery stays at 80%. With `input_suspend` the cable was cut and the battery slowly discharged. See the [device notes](devices/oneplus7/README.md#charging-switch).

## 2026-12-12

### Fixed

- **OnePlus 7:** on a USB-PD charger the 80% cut did not hold and the phone charged to 97% overnight. The driver kept reopening the input every 30 seconds or so. The charging switch now also sets `mmi_charging_enable`, which stops it. See the [analysis](docs/oneplus7-usb-pd.md).

## 2026-12-11

### Added

- **OnePlus 12:** `op12-fcc.sh` plugin, run on every ACC loop through a `: op12-fcc` line in `config.txt`.
- **Repository:** profiles for both devices, documentation, measurements, and scripts for comparison and validation.

### Changed

- **Both devices:** low-battery shutdown enabled at 5% (previously disabled). ACC powers the phone off once per discharge, only while unplugged and at least 15 minutes after boot. Deployed to both devices.
- **OnePlus 7:** the system's own charging control (80% limit) is now disabled, leaving ACC as the only controller. It had been holding charging off at 79% before ACC paused, which could prevent the 75–80% cycle.

### Fixed

- **OnePlus 7:** reconnecting the cable while paused restarted charging and made ACC discard its switch. The `op7-rearm.sh` plugin restores the cut, and the switch is now locked. See the [analysis](docs/oneplus7-input-suspend.md).
- **OnePlus 7:** ACC learned the battery current sign backwards and discarded its charging switch once the system's charging control was disabled. The `op7-polarity.sh` plugin pins the sign. See the [analysis](docs/oneplus7-current-polarity.md).
- **OnePlus 12:** the 1,250 mA limit was not enforced with the everyday charger, which delivered about 1,700 mA to the battery. The plugin now reasserts it.
- **OnePlus 12:** the OnePlus charger bypassed the limit through fast charging (3,450 mA). SUPERVOOC and UFCS are now disabled while the ACC limit is 2,000 mA or less.

### Removed

- **OnePlus 12:** the `.restrict-nobind` marker, which ACC had created after concluding that `restrict_cur` had no effect.

### Decisions

- **The limit stays at 1,250 mA** rather than 1,500 mA. The higher value would still need the plugin. It is also the SUPERVOOC minimum, so allowing fast charging would defeat the 750 mA thermal reduction.

### Known issues

- **OnePlus 7:** the OnePlus charger stopped supplying power 17 seconds into fast charging. See the [incident report](docs/oneplus7-oem-charger.md).
