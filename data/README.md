# Measurements

## `2026-12-11-oneplus12-charging.csv`

OnePlus 12 charging sessions between 04:15 and 13:57, recorded with the logger now published as [`log-charging.sh`](../devices/oneplus12/tools/log-charging.sh). It contains a row about every 5 seconds while a charger is connected, plus one for each connection and disconnection. Column and event names were translated to English after recording; the values are unchanged.

| Column | Description |
| --- | --- |
| `timestamp` | Local date and time |
| `event` | `connected`, `disconnected` or `sample` |
| `charger_type` | Detected type: `PD_PPS` (everyday charger), `BrickID` (OnePlus charger) or `CDP` (computer) |
| `battery_pct` | Battery level (%) |
| `battery_current_ma` | Battery current (mA), **negative while charging** |
| `charge_counter_uah` | Charge counter (µAh) |
| `battery_temp_decic` | Battery temperature (tenths of °C) |
| `usb_current_ma`, `usb_voltage_mv` | USB input current and voltage |
| `usb_current_limit_ua` | USB input limit (µA) |
| `acc_limit_ua` | ACC limit in `restrict_cur` (µA) |
| `effective_fcc`, `effective_icl`, `cool_down` | Effective firmware limit and the voter behind it, as `voter:value` |
| `charging_enabled` | `1` when charging is allowed, `0` when paused |
| `screen_brightness` | Screen brightness, `0` when off |

`charger_type` can take a few samples to settle after a connection.
