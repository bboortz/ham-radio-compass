#!/bin/sh
# test_HRC_002_bundle_gate.sh — the PR gate builds the app bundles
# Story: docs/stories/HRC-002-expo-59-bundle-gate.md
# CAPs:  dev-cycle.bundle-gate

set -u
pass=0; fail=0
ok() { pass=$((pass + 1)); }
no() { fail=$((fail + 1)); echo "FAIL $1"; }

cd "$(dirname "$0")/../.." || exit 1

# ----- Scenario 1 — the gate builds both platforms ------------------------
if make -n ci-branch 2>/dev/null | grep -Fq 'npm run bundle'; then ok; else no "ci-branch does not run the bundle step"; fi
script=$(sed -n 's/^ *"bundle": "\(.*\)",*$/\1/p' package.json)
for want in "expo export" "--platform android" "--platform ios"; do
  case $script in *"$want"*) ok ;; *) no "bundle script lacks '$want'" ;; esac
done

# ----- Scenario 2 — Expo and its packages share one SDK major -------------
major() { sed -n "s/^ *\"$1\": \"[~^]*\([0-9]*\)\..*/\1/p" package.json; }
sdk=$(major expo)
[ -n "$sdk" ] && ok || no "no expo version found"
for p in expo-location expo-sensors expo-splash-screen expo-status-bar; do
  [ "$(major "$p")" = "$sdk" ] && ok || no "$p is on major '$(major "$p")', expo on '$sdk'"
done

# ----- Scenario 3 — app.json has no fields that SDK 59 rejects ------------
for f in newArchEnabled edgeToEdgeEnabled splash; do
  if grep -q "\"$f\":" app.json; then no "app.json still has $f"; else ok; fi
done

echo "pass=$pass fail=$fail"
[ "$fail" = 0 ]
