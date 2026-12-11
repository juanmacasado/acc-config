#!/usr/bin/env bash
# Offline checks for the stored configuration. Run before committing; CI runs it too.

# SPDX-License-Identifier: GPL-3.0-or-later
# Copyright (C) 2026 Juanma Casado
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."

failures=0
fail() { printf 'FAIL  %s\n' "$*"; failures=$((failures + 1)); }
pass() { printf 'ok    %s\n' "$*"; }
# section <name> <failures before>: report a group of checks only if none of them failed.
section() { [ "$failures" != "$2" ] || pass "$1"; }

# Settings every device must define, and the charging policy they must share.
required=(configVerCode capacity temperature cooldownCurrent chargingSwitch maxChargingCurrent)
shared=(capacity temperature cooldownCurrent maxChargingVoltage offMid allowIdleAbovePcap prioritizeBattIdleMode)

setting() { sed -n "s/^$2=//p" "$1"; }

while IFS= read -r f; do
  if bash -n "$f"; then pass "syntax: $f"; else fail "syntax: $f"; fi
done < <(find devices scripts -name '*.sh' -o -name config.txt | sort)

before=$failures
for config in devices/*/config.txt; do
  for key in "${required[@]}"; do
    [ "$(grep -c "^$key=" "$config")" = 1 ] || fail "$config: expected exactly one '$key'"
  done
done
section "required settings" "$before"

before=$failures
reference=devices/oneplus12/config.txt
for config in devices/*/config.txt; do
  for key in "${shared[@]}"; do
    [ "$(setting "$config" "$key")" = "$(setting "$reference" "$key")" ] ||
      fail "$config: '$key' differs from $reference"
  done
  limit=$(setting "$config" maxChargingCurrent); limit=${limit#(}; limit=${limit%% *}
  want=$(setting "$reference" maxChargingCurrent); want=${want#(}; want=${want%% *}
  [ "$limit" = "$want" ] || fail "$config: current limit $limit differs from $want"
done
section "shared charging policy" "$before"

if [ "$failures" -gt 0 ]; then printf '\n%d check(s) failed\n' "$failures"; exit 1; fi
printf '\nAll checks passed\n'
