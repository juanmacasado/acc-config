# OnePlus 7: ACC discards a working charging switch

| | |
| --- | --- |
| Status | Resolved on 2026-12-11 |
| Affected | OnePlus 7, ACC `v2025.5.18-6.5.1-rc26` |
| Fix | [`op7-polarity.sh`](../devices/oneplus7/plugins/op7-polarity.sh) |

## Problem

After the system's own charging control was disabled, ACC paused charging at 80% but did not recognise its own pause. It cleared `chargingSwitch` and cycled through other controls, briefly restoring the 5,400 mA default current each time. The battery level did not rise above 80%.

## Root cause

ACC tells charging from discharging by the sign of `current_now`, which it learns by sampling the current while `battery/status` reads `Charging`.

On this phone the current is negative while charging and positive while discharging. After `input_suspend` cuts the input, the kernel keeps reporting `Charging` although the battery is discharging. ACC sampled that positive current and learned the sign backwards. From then on, every successful pause looked like a failure.

The system's charging control had been masking this: when it also stopped charging, the kernel status changed and ACC did not sample at the wrong time. Re-enabling it did not repair the learned sign.

## Fix

The plugin pins the correct sign on every ACC loop and sets ACC's own marker (`.dpol_unstable`) to stop it from learning the sign again.

## Verification

Tested on 2026-12-11 with the phone connected to a computer and the system's charging control disabled:

| Check | Result |
| --- | --- |
| Pause held | `input_suspend` and the configured switch unchanged for over 3 minutes |
| Resume | Charging restarted when the resume level was temporarily raised to 79% |
| Current limit | 1,244 mA peak |
| Stop at 80% | Input cut on reaching 80%; switch unchanged |

Not yet verified: behaviour after a reboot, and a natural resume at 75%.

This fix alone was not enough: ACC discarded the switch again after the cable was reconnected, for a [different reason](oneplus7-input-suspend.md).

## Rollback

Remove the plugin and its line from `config.txt`, then restart ACC. In a root shell:

```sh
A=/data/adb/vr25/acc-data
rm -f "$A/plugins/op7-polarity.sh"
sed -i '/^: op7-polarity;/d' "$A/config.txt"
/dev/acc -D restart
```
