#!/system/bin/sh
# SPDX-License-Identifier: GPL-3.0-or-later
# Copyright (C) 2026 Juanma Casado
# Log wired charging to a CSV file. Read-only; stops by itself after 24 hours.
L=/data/adb/vr25/acc-data/logs/oneplus12-charging.csv
B=/sys/class/power_supply/battery; U=/sys/class/power_supply/usb; V=/proc/oplus-votable
end=$(($(date +%s) + 86400)); prev=x
echo "timestamp,event,charger_type,battery_pct,battery_current_ma,charge_counter_uah,battery_temp_decic,usb_current_ma,usb_voltage_mv,usb_current_limit_ua,acc_limit_ua,effective_fcc,effective_icl,cool_down,charging_enabled,screen_brightness" > $L
effective(){ sed -n 's/.*effective=\([^ ]*\).*v=\([-0-9]*\).*/\1:\2/p' $V/$1/status; }
while [ $(date +%s) -lt $end ]; do
  on=$(cat $U/online); ev=sample
  [ "$on" = "$prev" ] || { [ "$on" = 1 ] && ev=connected || ev=disconnected; }
  if [ "$on" = 1 ] || [ $ev != sample ]; then
    echo "$(date +%F_%T),$ev,$(cat /sys/class/qcom-battery/usb_real_type),$(cat $B/capacity),$(cat $B/current_now),$(cat $B/charge_counter),$(cat $B/temp),$(($(cat $U/current_now)/1000)),$(($(cat $U/voltage_now)/1000)),$(cat $U/input_current_limit),$(cat /sys/class/qcom-battery/restrict_cur),$(effective WIRED_FCC),$(effective WIRED_ICL),$(effective COOL_DOWN),$(cat /sys/class/oplus_chg/battery/mmi_charging_enable),$(cat /sys/class/backlight/panel0-backlight/brightness 2>/dev/null)" >> $L
  fi
  prev=$on; [ "$on" = 1 ] && sleep 5 || sleep 10
done
