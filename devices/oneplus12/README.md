# OnePlus 12

| | |
| --- | --- |
| Model | PJD110 (`waffle`) |
| System | YAAP, Android 17, kernel 6.1.192 |
| Root | KernelSU Next |
| ACC | `v2025.5.18-6.5.1-rc26` |
| Battery | Two cells in series, 5,400 mAh equivalent |

## Charging controls

| Function | Control | Values |
| --- | --- | --- |
| Battery current limit | `/sys/class/qcom-battery/restrict_cur` | µA (`1250000`) |
| Enable the limit | `/sys/class/qcom-battery/restrict_chg` | `1` on, `0` off |
| Pause and resume charging | `/sys/devices/virtual/oplus_chg/battery/mmi_charging_enable` | `1` charge, `0` pause |

`maxChargingCurrent` also lists `usb/input_current_limit`. On this device it does not limit battery current, because the OPlus driver keeps applying its own value.

## `op12-fcc.sh` plugin

ACC loads the plugin when its daemon starts and runs it on every loop through this line in `config.txt`:

```sh
: op12-fcc; op12_fcc 2>/dev/null || :
```

It has two responsibilities:

1. **Standard charging:** rewrite `restrict_cur` whenever the effective firmware limit exceeds the ACC limit. Lower limits set by the phone's own protections are never raised.
2. **Fast charging:** disable SUPERVOOC and UFCS while the ACC limit is 2,000 mA or less. Removing the limit, or setting a higher one, restores fast charging.

See [the analysis](../../docs/oneplus12-current-limit.md) for the reasoning behind each part.

## Tools

Both scripts run on the device as root.

| Script | Purpose |
| --- | --- |
| [`log-charging.sh`](tools/log-charging.sh) | Log wired charging to CSV for up to 24 hours. Read-only |
| [`revert.sh`](tools/revert.sh) | Remove the plugin and release fast charging, keeping the rest of the profile |

## Operational notes

- **No limit applies for about 80 seconds after boot**, until the ACC daemon starts.
- **Fast charging is unavailable while the limit is active.** This is intentional.
- `current_now` is in mA and negative while charging.
- `charge_counter` rises at roughly twice the rate of `current_now` because of the two cells in series. This does not indicate excess current.
