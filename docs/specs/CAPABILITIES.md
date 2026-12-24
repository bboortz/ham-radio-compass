# Capabilities — ham-radio-compass

The source of truth for the mechanical, testable properties this repo
guarantees. HRC is a React Native/Expo app onboarded onto the shepherd
dev-cycle contract (SH-018); it had no `docs/stories/` chain until HRC-001
stood one up so the fleet-standard `verify-traceability` + `verify-index-status`
gates have a real tree to check.

Each row: a stable `cap.id`, a one-line description, the source story, and a
bidirectional pointer to the acceptance test that proves it. `make
verify-traceability` enforces the links: every `active` CAP must name a
non-empty Test, and every CAP id a test names must exist here.

Status values: `active` (implemented, test-linked), `design`, `deprecated`.

---

## Dev-cycle contract (SH-042 / SH-064 / SH-065 / SH-066)

| CAP                             | Description                                                                                                                                                                                            | Source  | Status | Test                                          |
| ------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ | ------- | ------ | --------------------------------------------- |
| `dev-cycle.tier.hook-commit`    | `make hook-commit` runs the fleet-standard fast commit tier: `COMMIT_STEPS = prettier-check secret-scan-staged` (format check + staged gitleaks scan). No full build or tsc/eslint in the commit tier. | HRC-001 | active | `test/acceptance/test_HRC_001_hook_tiers.sh`  |
| `dev-cycle.tier.hook-push`      | `make hook-push` runs the fleet-standard push tier: `PUSH_STEPS = check check-docs` (tsc/eslint + the docs chain).                                                                                     | HRC-001 | active | `test/acceptance/test_HRC_001_hook_tiers.sh`  |
| `dev-cycle.tier.check-docs`     | `make check-docs` aggregates the fleet docs gates: `verify-traceability verify-index-status verify-changelog`, and is wired into both `PUSH_STEPS` and `ci-branch`.                                    | HRC-001 | active | `test/acceptance/test_HRC_001_hook_tiers.sh`  |
| `dev-cycle.verify-traceability` | HRC vendors the canonical `scripts/verify-traceability.sh` (CAPs ↔ test ↔ story bidirectional links), with story/test globs adapted to HRC's `HRC-` id prefix.                                         | HRC-001 | active | `test/acceptance/test_HRC_001_hook_tiers.sh`  |
| `dev-cycle.verify-index-status` | HRC vendors the canonical `scripts/verify-index-status.sh` (INDEX row status ≠ story frontmatter status is a blocking check).                                                                          | HRC-001 | active | `test/acceptance/test_HRC_001_hook_tiers.sh`  |
| `dev-cycle.bundle-gate`         | `make ci-branch` runs `npm run bundle`, which builds the Android and iOS JS bundles with `expo export`. A dependency update that breaks the build fails its PR.                                        | HRC-002 | active | `test/acceptance/test_HRC_002_bundle_gate.sh` |
