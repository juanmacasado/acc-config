# OnePlus 7: charging restarts after reconnecting the cable

| | |
| --- | --- |
| Status | Fixed on 2026-12-11; physical reconnection verified on 2026-12-12. No longer applies since 2026-12-24, when `input_suspend` [left the switch](../devices/oneplus7/README.md#charging-switch) |
| Affected | OnePlus 7, ACC `v2025.5.18-6.5.1-rc26` |
| Fix | [`op7-rearm.sh`](../devices/oneplus7/plugins/op7-rearm.sh) and a locked charging switch |

## Problem

With charging paused at 77%, the cable was disconnected and connected again. The phone charged at about 1,150 mA although `input_suspend` still read `1`. ACC then discarded `input_suspend` as faulty, tried other controls and held charging off with `constant_charge_current_max` set to `0`. It briefly restored the 5,400 mA default while switching between them.

This happened with the [current sign](oneplus7-current-polarity.md) already pinned, so it is a separate fault.

## Root cause

`input_suspend` reports a software vote, not the hardware state. When charging is enabled, the charger driver's `hardware_init` clears the hardware suspend bit directly and leaves the vote in place. The node still reads `1`, but the input is open.

ACC skips a write when the node already holds the requested value. It therefore never repaired the cut, saw charging continue and blamed the switch.

## Fix

1. **Plugin.** On every ACC loop, just before ACC checks whether the battery is charging, `op7-rearm.sh` looks for `input_suspend` at `1` with at least 150 mA flowing into the battery. If so, it writes `0` and then `1`, which makes the driver suspend the input again.
2. **Locked switch.** The trailing `--` in `chargingSwitch=(battery/input_suspend 0 1 --)` tells ACC to warn and retry instead of choosing another switch.

## Verification

Tested on 2026-12-11. Toggling `mmi_charging_enable` runs the same driver path without touching the cable, and reproduced the fault: 1,244 mA with `input_suspend` at `1`.

| Check | Result |
| --- | --- |
| Cut restored | Within about 15 seconds in both simulated reconnections |
| Switch | Unchanged throughout |
| Resume | Charging restarted when the resume level was temporarily raised to 77% |
| Current limit | 1,245 mA peak |
| Stop at 80% | Input cut on reaching 80% and held |

Not yet verified: behaviour after a reboot, and a natural resume at 75%.

On a USB-PD charger the driver reopens the input repeatedly, not only on reconnection, so this plugin alone is not enough. Since 2026-12-12 the switch also includes `mmi_charging_enable`; see [the USB-PD analysis](oneplus7-usb-pd.md).

After reconnecting the cable while paused, the phone can charge for a few seconds until ACC next checks the switch. This is expected.

## Rollback

In a root shell:

```sh
A=/data/adb/vr25/acc-data
rm -f "$A/plugins/op7-rearm.sh"
sed -i '/^: op7-rearm;/d' "$A/config.txt"
/dev/acc -s "s=battery/input_suspend 0 1"
echo 1 > /sys/class/oplus_chg/battery/mmi_charging_enable
/dev/acc -D restart
```
