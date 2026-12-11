# OnePlus 12: battery current limit not enforced

| | |
| --- | --- |
| Status | Resolved on 2026-12-11 |
| Affected | OnePlus 12, ACC `v2025.5.18-6.5.1-rc26` |
| Fix | [`op12-fcc.sh`](../devices/oneplus12/plugins/op12-fcc.sh) |

## Problem

With ACC configured for 1,250 mA, the battery received considerably more:

| Charger | Measured battery current |
| --- | --- |
| Everyday charger (USB PD) | About 1,700 mA |
| OnePlus charger (SUPERVOOC) | Up to 3,450 mA |

## Root cause

Two independent faults were involved.

**Standard charging.** `restrict_cur` and the OPlus charger driver write the same firmware limit. When a charger is connected, OPlus applies its own 2,000 mA over the ACC value. `restrict_cur` still reads `1250000`, so ACC assumes the limit is in place and does not write it again.

**Fast charging.** SUPERVOOC and UFCS bypass that limit entirely. Their minimum is also 1,500 mA, so they cannot comply with 1,250 mA.

## Fix

On every ACC loop, the plugin compares the ACC limit with the effective firmware limit in `/proc/oplus-votable/WIRED_FCC/status` and rewrites it when needed. It also forces `VOOC_DISABLE` and `UFCS_DISABLE`, so the OnePlus charger falls back to standard 5 V charging.

The phone's thermal protections remain active: the plugin acts only when the firmware limit is higher than the ACC limit.

## Verification

Battery current while charging, sampled about every 5 seconds:

| Test | Level | Samples | Median | Peak |
| --- | --- | --- | --- | --- |
| Everyday charger, 8.9 V | 61 → 75% | 200 | 1,178 mA | 1,180 mA |
| OnePlus charger, **before** disabling fast charging | 70 → 71% | 6 | 3,101 mA | 3,450 mA |
| OnePlus charger, first connection | 73 → 75% | 43 | 946 mA | 1,011 mA |
| OnePlus charger, reconnected until cut-off | 75 → 80% | 63 | 997 mA | 1,013 mA |

Source: [`2026-12-11-oneplus12-charging.csv`](../data/2026-12-11-oneplus12-charging.csv).

Also verified:

- **Stop at 80%:** with the OnePlus charger still connected, battery current fell to about 6 mA and the charge counter stopped rising.
- **Reboot:** ACC, the plugin and the fast-charging block were all active about 80 seconds after boot.
- **Screen state:** with the OnePlus charger, current peaked at 1,007 mA with the screen on and 1,013 mA with it off.

Not yet verified:

- Stop at 80% with the everyday charger.
- Booting with the OnePlus charger already connected.

## Rejected alternatives

| Option | Reason |
| --- | --- |
| `usb/input_current_limit` | Reverts to 2,000 mA; battery current stays near 1,700 mA |
| Writing to `battery/current_now` | Only effective with the screen off |
| `cool_down` | Limits USB input to 1,200 mA, and only with the screen on |
| Raising the limit to 1,500 mA | Still needs the plugin, and fast charging would defeat the 750 mA thermal reduction |
