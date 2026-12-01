# Plan — HRC-001 dev-cycle contract bootstrap + hook-tier convergence

## Goals

- Stand up a real `docs/` traceability chain (CAPABILITIES + story + INDEX +
  this plan) so the fleet-standard verifiers have a tree to check.
- Vendor the canonical `scripts/verify-traceability.sh` +
  `scripts/verify-index-status.sh` from the shepherd hub.
- Converge the hook tiers to the SH-064/065/066 contract.

## Scope

- `docs/specs/CAPABILITIES.md`, `docs/stories/INDEX.md`,
  `docs/stories/HRC-001-dev-cycle-contract.md`, this plan.
- `scripts/verify-traceability.sh`, `scripts/verify-index-status.sh` (vendored;
  `SH-`/`test_SH_*` globs adapted to `HRC-`/`test_HRC_*`).
- `test/acceptance/test_HRC_001_hook_tiers.sh`.
- `Makefile`: `COMMIT_STEPS`, `PUSH_STEPS`, new `secret-scan-staged`,
  `check-docs`, `verify-traceability`, `verify-index-status` targets; `ci-branch`
  routed through `check-docs`.
- Hook rewiring: `.husky/pre-commit` → `make hook-commit`;
  `.pre-commit-config.yaml` `gitleaks-system` → pre-push stage only.

## Non-goals

- No VERSION bump / release. No new unit-test harness.

## Testing strategy

- `make hook-commit`, `make hook-push`, `make check-docs` all exit 0.
- `make check` (full gate = `npm run check`) green.
- `shepherd-bump --verify-precommit / --verify-prepush / --verify-secret-scan
--root .` all exit 0.
- `sh test/acceptance/test_HRC_001_hook_tiers.sh` exits 0.

## Testing commands

```sh
make hook-commit && make hook-push && make check-docs && make check
sh test/acceptance/test_HRC_001_hook_tiers.sh
~/git/shepherd/bin/shepherd-bump --verify-precommit --root .
~/git/shepherd/bin/shepherd-bump --verify-prepush  --root .
~/git/shepherd/bin/shepherd-bump --verify-secret-scan --root .
```
