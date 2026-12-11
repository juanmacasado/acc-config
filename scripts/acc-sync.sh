#!/usr/bin/env bash
# Compare the ACC configuration on the connected device with this repository.
# Read-only on the device side: nothing is ever written to the phone.
#
#   scripts/acc-sync.sh diff   show what differs from the repository
#   scripts/acc-sync.sh pull   copy the device state into devices/
#
# With several devices connected: ANDROID_SERIAL=<serial> scripts/acc-sync.sh diff
#
# Exit status: 0 in sync (or pulled), 1 differences found, 2 error.

# SPDX-License-Identifier: GPL-3.0-or-later
# Copyright (C) 2026 Juanma Casado
set -euo pipefail

readonly ACC_DATA=/data/adb/vr25/acc-data
root=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)

die() { printf 'error: %s\n' "$*" >&2; exit 2; }

# Commands go through stdin because "adb shell su -c" drops quoting.
remote() { printf '%s\n' "$1" | adb shell su; }

# Drop comments (ACC appends its manual to config.txt) and redundant blank lines,
# so that a difference is always a change in behaviour.
normalize() {
  sed -e 's/\r$//' -e '/^#/d' -e 's/[[:space:]]*$//' | cat -s | sed -e '/./,$!d' -e '${/^$/d}'
}

cmd=${1:-}
case $cmd in diff|pull) ;; *) sed -n '2,10s/^# \{0,1\}//p' "$0"; exit 2;; esac

command -v adb >/dev/null || die "adb not found"
[ "$(adb get-state 2>/dev/null || true)" = device ] ||
  die "connect a single device with USB debugging authorized, or set ANDROID_SERIAL"

model=$(adb shell getprop ro.product.model </dev/null | tr -d '\r')
case $model in
  PJD110) name=oneplus12;;
  GM1901) name=oneplus7;;
  *) die "unsupported model: $model";;
esac
dest=$root/devices/$name

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
mkdir -p "$tmp/plugins"

remote "cat $ACC_DATA/config.txt" > "$tmp/raw" || true
normalize < "$tmp/raw" > "$tmp/config.txt"
grep -q '^capacity=(' "$tmp/config.txt" || die "cannot read the ACC configuration (missing root access?)"

remote "ls $ACC_DATA/plugins/ && echo __end__" | tr -d '\r' > "$tmp/list" || true
grep -qx __end__ "$tmp/list" || die "cannot list the ACC plugins"
while IFS= read -r f; do
  case $f in *.sh) remote "cat $ACC_DATA/plugins/$f" > "$tmp/plugins/$f";; esac
done < "$tmp/list"

status=0
# compare <file relative to devices/<name>>
compare() {
  local repo=$dest/$1 device=$tmp/$1
  [ -f "$repo" ] || repo=/dev/null
  [ -f "$device" ] || device=/dev/null
  diff -u --label "repository/$1" --label "device/$1" \
    <(normalize < "$repo") <(normalize < "$device") && return 0
  status=1
  [ "$cmd" = pull ] || return 0
  if [ "$device" = /dev/null ]; then rm -- "$dest/$1"; else cp -- "$device" "$dest/$1"; fi
}

compare config.txt
while IFS= read -r f; do
  compare "plugins/$f"
done < <({ ls "$dest/plugins"; ls "$tmp/plugins"; } | sort -u)

if [ "$status" = 0 ]; then
  echo "$name: in sync"
elif [ "$cmd" = pull ]; then
  echo "$name: repository updated; review with git diff, then commit"
  status=0
fi
exit "$status"
