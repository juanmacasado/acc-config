# OnePlus 7

| | |
| --- | --- |
| Model | GM1901 (guacamoleb) |
| System | Infinity X, Android 17, kernel 4.14.357 |
| ACC | `v2025.5.18-6.5.1-rc26` |

## Charging controls

Paths are relative to `/sys/class/power_supply/` unless absolute.

| Function | Control | Values |
| --- | --- | --- |
| Battery current limit | `battery/constant_charge_current_max` | µA (`1250000`) |
| Pause and resume charging | `battery/input_suspend` | `0` charge, `1` pause |
| Driver charging enable, paired with `input_suspend` | `/sys/class/oplus_chg/battery/mmi_charging_enable` | `1` charge, `0` pause |

While paused, `input_suspend` cuts USB input and the phone runs on battery even when plugged in. The level therefore drops gradually to 75% before charging resumes.

## `ctrl-files.sh` plugin

Restricts ACC to `battery/constant_charge_current_max` for both the normal limit and the thermal reduction. ACC would otherwise also try controls that this firmware does not honour.

## `op7-polarity.sh` plugin

Pins the sign of `current_now` (negative while charging), which ACC can otherwise learn backwards during a pause. It runs on every ACC loop through this line in `config.txt`:

```sh
: op7-polarity; op7_polarity 2>/dev/null || :
```

See [the analysis](../../docs/oneplus7-current-polarity.md).

## `op7-rearm.sh` plugin

Restores the `input_suspend` cut when the driver drops it, for example after the cable is reconnected. It runs on every ACC loop through this line in `config.txt`:

```sh
: op7-rearm; op7_rearm 2>/dev/null || :
```

The switch is also locked with a trailing `--`, so ACC warns instead of replacing it. See [the analysis](../../docs/oneplus7-input-suspend.md).

## Charging switch

```sh
chargingSwitch=(battery/input_suspend 0 1 /sys/class/oplus_chg/battery/mmi_charging_enable 1 0 --)
```

`input_suspend` alone does not hold the pause on a USB-PD charger, because the driver keeps reopening the input. `mmi_charging_enable=0` stops it. The kernel resets that node to `1` on unplug, and ACC sets it back to `0` at its next check. See [the USB-PD analysis](../../docs/oneplus7-usb-pd.md).

## Operational notes

- **Do not use the OnePlus charger with its own cable.** The limit is not guaranteed during fast charging. See the [open issue](../../docs/oneplus7-oem-charger.md).
- **The limit took about 28 seconds to apply** after plugging in, measured on one connection.
- **Keep the system's own charging control disabled.** It writes `mmi_charging_enable`, which ACC now also uses, so the two would fight over the same node. This is a system setting (`charging_control_enabled`), so it is not part of `config.txt` and `acc-sync.sh` does not check it.
- **ACC applies the current limit once charging is active.** While charging is held off, `constant_charge_current_max` can still read its default of `5400000`. When charging resumed on 2026-12-11, the limit was in place about 15 seconds later.
- The OnePlus 12 plugin is not compatible: this kernel does not expose `/proc/oplus-votable`.
