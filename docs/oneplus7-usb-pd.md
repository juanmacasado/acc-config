# OnePlus 7: the 80% cut does not hold on a USB-PD charger

| | |
| --- | --- |
| Status | Fixed on 2026-12-12. Since 2026-12-24 the switch is [only `mmi_charging_enable`](../devices/oneplus7/README.md#charging-switch) |
| Affected | OnePlus 7, ACC `v2025.5.18-6.5.1-rc26`, USB Power Delivery chargers |
| Fix | `mmi_charging_enable` added to the locked charging switch |

## Problem

Overnight on a USB-PD charger (`real_type=USB_PD`, 5 V), ACC paused at 80% but the phone kept charging to 97%. The battery stayed at 22–24 °C. ACC warned that the pause could not be confirmed and later that the level had passed the limit. On a computer port (`USB_CDP`) the same configuration held the pause.

## Root cause

On a PD charger the charger driver keeps opening the USB input on its own, about every 30 seconds, while `input_suspend` still reads `1`. This is the same fault as on [reconnection](oneplus7-input-suspend.md), but it repeats for as long as the charger is connected. `op7-rearm.sh` closed the input each time, yet the phone charged at about 480 mA for roughly 20 seconds of every 33, which was enough to reach 97% overnight.

`mmi_charging_enable` is the driver's own charging enable. While it is `0`, the routine that would reopen the input returns early. The kernel sets it back to `1` when the cable is unplugged.

## Measurement

Tested on 2026-12-12 at 96%, paused, on the PD charger, sampling every 3 seconds.

| Phase | Control | Samples charging (≥ 150 mA into the battery) |
| --- | --- | --- |
| A, 3 minutes | `input_suspend=1` with `op7-rearm.sh` | 31 of 60, at about 480 mA |
| B, 5 minutes | `input_suspend=1` and `mmi_charging_enable=0` | 0 of 100 |

With `mmi_charging_enable=0` left in place, the phone then stayed on the PD charger for over an hour and dropped from 96% to 90% without charging.

## Fix

The charging switch is now a group of two nodes, still locked with `--`:

```sh
chargingSwitch=(battery/input_suspend 0 1 /sys/class/oplus_chg/battery/mmi_charging_enable 1 0 --)
```

ACC writes `input_suspend=1` then `mmi_charging_enable=0` to pause, and the reverse to resume. `input_suspend` remains the primary control. ACC skips a write when a node already holds its value, so once the kernel resets `mmi_charging_enable` to `1` on reconnection, the next ACC check writes `0` again. `op7-rearm.sh` stays as a second layer.

The node lives under `/sys/class/oplus_chg`, outside `/sys/class/power_supply`, so the switch uses its absolute path.

The system's own charging control (LineageHealth) also writes `mmi_charging_enable`. It must stay disabled, or it would fight ACC over the same node.

## Verification

Tested on 2026-12-12 on a computer port at 89%.

| Check | Result |
| --- | --- |
| Switch applied | ACC wrote `mmi_charging_enable=0` within 6 seconds; status `Not charging` |
| Simulated reconnection (`mmi_charging_enable` set to `1`) | Cut restored within 4 seconds |
| Physical reconnection, PD charger to computer | Cut restored in the same second as the plug event |
| Resume (thresholds temporarily raised to 95/92%) | Both nodes released within 6 seconds; charging at about 1,065 mA |
| Pause (thresholds back to 80/75%) | Both nodes set within 3 seconds; battery discharging |

Not yet verified: a full night on the PD charger, a natural resume at 75%, and behaviour after a reboot.

## Rollback

In a root shell:

```sh
/dev/acc -s "s=battery/input_suspend 0 1 --"
echo 1 > /sys/class/oplus_chg/battery/mmi_charging_enable
```
