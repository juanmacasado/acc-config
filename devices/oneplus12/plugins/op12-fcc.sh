# SPDX-License-Identifier: GPL-3.0-or-later
# Copyright (C) 2026 Juanma Casado
#
# OnePlus 12 (waffle): enforce ACC's battery current limit.
#
# 1) Standard charging (USB, PD/PPS): restrict_cur and the OPlus charger driver write the same
#    firmware property. When a charger is connected, OPlus applies its own 2000 mA on top;
#    restrict_cur still reads back ACC's value, so ACC never rewrites it. The limit is reasserted on
#    every daemon loop (the ": op12-fcc" line in config.txt) with whatever value ACC has set, and a
#    lower limit voted by the firmware is never raised.
# 2) SUPERVOOC/UFCS: these bypass that limit (3450 mA measured) and cannot go below 1500 mA. While
#    ACC's limit is 2000 mA or less they are forced off and the charger falls back to standard
#    charging. With no limit, or a higher one, they are released and fast charging returns.
op12_fcc() {
  ${isAccd:-false} || return 0
  local n=/sys/class/qcom-battery p=/proc/oplus-votable on= en= cur= eff= l= v= want=0 fa=

  case "${maxChargingCurrent[0]-}" in
    ''|*[!0-9]*) ;;
    *) [ "${maxChargingCurrent[0]}" -gt 2000 ] || want=1;;
  esac
  for v in VOOC_DISABLE UFCS_DISABLE; do
    [ -f $p/$v/force_active ] || continue
    read -r fa < $p/$v/force_active || continue
    [ "$fa" != $want ] || continue
    echo 1 > $p/$v/force_val && echo $want > $p/$v/force_active
  done

  read -r on < /sys/class/power_supply/usb/online || return 0
  read -r en < $n/restrict_chg || return 0
  read -r cur < $n/restrict_cur || return 0
  [ "$on" = 1 ] && [ "$en" = 1 ] || return 0
  while read -r l; do
    case $l in *effective=*) eff=${l##*v=};; esac
  done < $p/WIRED_FCC/status
  case "$cur:$eff" in :*|*:|*[!0-9:]*) return 0;; esac
  [ $((eff * 1000)) -gt "$cur" ] || return 0
  echo "$cur" > $n/restrict_cur
  return 0
}
