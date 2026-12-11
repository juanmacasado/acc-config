# SPDX-License-Identifier: GPL-3.0-or-later
# Copyright (C) 2026 Juanma Casado
#
# OnePlus 7 (guacamoleb): pin the battery current sign that ACC uses to detect charging.
#
# On this phone current_now is negative while charging and positive while discharging. ACC learns
# the sign by sampling the current while battery/status reads "Charging", but the kernel keeps
# reporting "Charging" after input_suspend cuts the input. ACC then samples the discharge current,
# learns the sign backwards, sees every pause as a failure and discards a working charging switch.
#
# Runs on every daemon loop (the ": op7-polarity" line in config.txt). The .dpol_unstable marker is
# ACC's own way to stop re-learning the sign; ACC clears it on each cable event.
op7_polarity() {
  ${isAccd:-false} || return 0
  [ "${_DPOL-}" = + ] || sdp +
  [ -f $TMPDIR/.dpol_unstable ] || : > $TMPDIR/.dpol_unstable
  return 0
}
