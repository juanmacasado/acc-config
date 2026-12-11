# SPDX-License-Identifier: GPL-3.0-or-later
# Copyright (C) 2026 Juanma Casado
#
# Use the battery's charge-current control for both the regular cap and cooldown.
ls_curr_ctrl_files() {
  printf '%s\n' 'battery/constant_charge_current_max'
}
