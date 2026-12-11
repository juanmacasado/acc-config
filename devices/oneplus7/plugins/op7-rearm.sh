# SPDX-License-Identifier: GPL-3.0-or-later
# Copyright (C) 2026 Juanma Casado
#
# OnePlus 7 (guacamoleb): restore an input_suspend cut that the kernel dropped.
#
# When a cable is connected, the charger driver clears the hardware suspend bit but leaves the
# vote behind input_suspend in place. The node still reads 1 while the battery charges. ACC skips
# writes that would not change a node, so it never repairs this and blames the charging switch.
#
# Runs on every daemon loop (the ": op7-rearm" line in config.txt), just before ACC checks whether
# the battery is charging. Only a 0 -> 1 transition makes the driver suspend the input again.
op7_rearm() {
  ${isAccd:-false} || return 0
  local n=/sys/class/power_supply/battery i=
  [ "$(cat $n/input_suspend)" = 1 ] || return 0
  i=$(cat $n/current_now)
  case $i in -[0-9]*) ;; *) return 0;; esac
  [ ${i#-} -ge 150 ] || return 0
  echo 0 > $n/input_suspend
  echo 1 > $n/input_suspend
  _wlog "op7-rearm: input_suspend read 1 while charging at $i mA; cut applied again" || :
  return 0
}
