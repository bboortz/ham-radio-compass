---
id: HRC-001
slug: dev-cycle-contract
status: shipped
created: 2026-12-01
owner: @benni
---

# HRC-001 — Stand up the dev-cycle docs chain + converge hook tiers

> HRC was onboarded onto the shepherd dev-cycle contract (SH-018) but never
> grew a `docs/stories/` traceability chain, so the fleet-standard
> `verify-traceability` + `verify-index-status` gates had nothing real to
> check. The SH-064/065/066 fleet convergence standardises the commit/push
> hook tiers and requires every managed repo's `check-docs` to run those two
> verifiers. This story bootstraps the chain (CAPABILITIES + this story + plan
>
> - INDEX) and vendors the canonical scripts so HRC runs the same checks as
>   the rest of the fleet.

## 1. Who is the consumer?

- The agent or human pushing to HRC, who now gets the same fast commit tier
  (format + staged secret scan) and push tier (tsc/eslint + docs chain) as
  every other fleet repo.
- The shepherd fleet audit, which expects each managed repo to carry a real
  `verify-traceability` / `verify-index-status` gate rather than a stub.

## 2. When does the story fire?

- Every `git commit` (husky `pre-commit` → `make hook-commit` =
  `prettier-check` + `secret-scan-staged`).
- Every `git push` (husky `pre-push` → `make hook-push` = `check` +
  `check-docs`) and every `ci-branch` run.

## 3. What is the contract?

- `COMMIT_STEPS = prettier-check secret-scan-staged` (fast static + staged
  gitleaks; no full build/typecheck in the commit tier).
- `PUSH_STEPS = check check-docs`, where `check-docs = verify-traceability
verify-index-status verify-changelog`.
- `scripts/verify-traceability.sh` + `scripts/verify-index-status.sh` are the
  canonical fleet implementations (copied verbatim from the shepherd hub, with
  the story/test globs adapted to HRC's `HRC-` id prefix).

## 4. Non-goals

- No in-band unit-test harness (Expo device builds stay on EAS; `check` is the
  stand-in, per SH-018).
- No VERSION bump — HRC versions from `package.json` and this is a tooling
  convergence, not a release.

## 9. Capabilities delivered or extended

- `dev-cycle.tier.hook-commit` — commit tier converged to `prettier-check
secret-scan-staged`.
- `dev-cycle.tier.hook-push` — push tier converged to `check check-docs`.
- `dev-cycle.tier.check-docs` — new aggregate gate wired into `PUSH_STEPS` +
  `ci-branch`.
- `dev-cycle.verify-traceability` — vendored canonical traceability gate.
- `dev-cycle.verify-index-status` — vendored canonical INDEX-drift gate.

---
