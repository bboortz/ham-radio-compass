#!/bin/sh
# test_HRC_001_hook_tiers.sh — hook-commit + hook-push fleet-tier wrappers
# (SH-042; converged to the SH-064/065/066 contract by HRC-001).
# Story: docs/stories/HRC-001-dev-cycle-contract.md
# CAPs:  dev-cycle.tier.hook-commit, dev-cycle.tier.hook-push,
#        dev-cycle.tier.check-docs, dev-cycle.verify-traceability,
#        dev-cycle.verify-index-status
#
# HRC mapping (SH-064/065/066 contract):
#   COMMIT_STEPS = prettier-check secret-scan-staged
#   PUSH_STEPS   = check check-docs
#   check-docs   = verify-traceability verify-index-status verify-changelog

set -u
pass=0; fail=0

assert_rc() { want=$1; shift; "$@" >/dev/null 2>&1; rc=$?
  if [ "$rc" = "$want" ]; then pass=$((pass + 1))
  else fail=$((fail + 1)); echo "FAIL want=$want got=$rc: $*"; fi; }

assert_grep() { needle=$1; shift
  if "$@" 2>&1 | grep -Fq -- "$needle"; then pass=$((pass + 1))
  else fail=$((fail + 1)); echo "FAIL output missing '$needle' from $*"; fi; }

here=$(cd "$(dirname "$0")" && pwd)
repo=$(cd "$here/../.." && pwd)
cd "$repo" || exit 1

# ----- Scenario 1 — hook-commit + hook-push declared .PHONY ---------------
# Line-continuation tolerant: fold logical .PHONY: line to one line then grep.
phony=$(awk '/^\.PHONY:/{flag=1} flag{printf "%s ", $0; if ($0 !~ /\\$/) {print ""; flag=0}}' Makefile)
if printf '%s' "$phony" | grep -Fq "hook-commit"; then pass=$((pass + 1)); else fail=$((fail + 1)); echo "FAIL .PHONY missing hook-commit"; fi
if printf '%s' "$phony" | grep -Fq "hook-push";   then pass=$((pass + 1)); else fail=$((fail + 1)); echo "FAIL .PHONY missing hook-push"; fi
if printf '%s' "$phony" | grep -Fq "prettier-check"; then pass=$((pass + 1)); else fail=$((fail + 1)); echo "FAIL .PHONY missing prettier-check"; fi

# ----- Scenario 2 — dry-run resolves without executing recipes ------------
assert_rc 0 make -n hook-commit
assert_rc 0 make -n hook-push
assert_rc 0 make -n prettier-check

# ----- Scenario 3 — hook-commit dry-run invokes the commit steps ----------
# HRC COMMIT_STEPS = prettier-check → expands to `npx prettier . --check`.
assert_grep "npx prettier"   make -n hook-commit
assert_grep "--check"        make -n hook-commit

# ----- Scenario 4 — hook-push dry-run invokes the push steps --------------
# HRC PUSH_STEPS = check → expands to `npm run check`.
assert_grep "npm run check"  make -n hook-push

# ----- Scenario 5 — SH-064/065/066 contract members ----------------------
# Commit tier adds the staged secret scan; it must NOT drag in tsc/eslint.
assert_grep "secret-scan.sh staged" make -n hook-commit
if make -n hook-commit 2>&1 | grep -Fq "npm run check"; then
  fail=$((fail + 1)); echo "FAIL hook-commit must not run 'npm run check'"
else pass=$((pass + 1)); fi
# Push tier + check-docs run the three fleet docs gates.
assert_grep "verify-traceability.sh"  make -n hook-push
assert_grep "verify-index-status.sh"  make -n hook-push
assert_grep "verify-changelog.sh"     make -n hook-push
assert_grep "verify-traceability.sh"  make -n check-docs
assert_grep "verify-index-status.sh"  make -n check-docs
assert_grep "verify-changelog.sh"     make -n check-docs
# Vendored scripts present + executable.
assert_rc 0 test -x scripts/verify-traceability.sh
assert_rc 0 test -x scripts/verify-index-status.sh

# ---------------------------------------------------------------------------
echo "pass=$pass fail=$fail"
[ "$fail" = 0 ]
