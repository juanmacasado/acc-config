#!/system/bin/sh
# SPDX-License-Identifier: GPL-3.0-or-later
# Copyright (C) 2026 Juanma Casado
# Run on the device as root: removes the current-limit fix and keeps the rest of the profile.
A=/data/adb/vr25/acc-data; B=$A/backup-limite-20261211
rm -f $A/plugins/op12-fcc.sh
sed -i '/^: op12-fcc;/d' $A/config.txt
[ ! -f $B/restrict-nobind ] || cp $B/restrict-nobind $A/.restrict-nobind
/dev/acc -D restart
for v in VOOC_DISABLE UFCS_DISABLE; do echo 0 > /proc/oplus-votable/$v/force_active; done
