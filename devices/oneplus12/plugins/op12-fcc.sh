# OnePlus 12 (waffle): enforce ACC's battery current limit.
#
# restrict_cur and the OPlus charger driver write the same firmware property. When a PD charger is
# connected, OPlus applies its own 2000 mA on top; restrict_cur still reads back ACC's value, so ACC
# never rewrites it. This function reasserts the limit on every daemon loop (the ": op12-fcc" line in
# config.txt). It uses whatever value ACC has set (normal limit or thermal reduction) and never
# raises a lower limit voted by the firmware.
op12_fcc() {
  ${isAccd:-false} || return 0
  local n=/sys/class/qcom-battery on= en= cur= eff= l=
  read -r on < /sys/class/power_supply/usb/online || return 0
  read -r en < $n/restrict_chg || return 0
  read -r cur < $n/restrict_cur || return 0
  [ "$on" = 1 ] && [ "$en" = 1 ] || return 0
  while read -r l; do
    case $l in *effective=*) eff=${l##*v=};; esac
  done < /proc/oplus-votable/WIRED_FCC/status
  case "$cur:$eff" in :*|*:|*[!0-9:]*) return 0;; esac
  [ $((eff * 1000)) -gt "$cur" ] || return 0
  echo "$cur" > $n/restrict_cur
  return 0
}
