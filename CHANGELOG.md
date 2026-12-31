# Changelog

All notable changes to this project are documented in this file.
Format loosely follows [Keep a Changelog](https://keepachangelog.com/en/1.0.0/).
This file was seeded retroactively from git history (no `docs/stories/` exist
in this repo to source from); earlier releases are summarized from commit
history, not from per-change records kept at the time.

## [Unreleased]

### Security

- The `ws` override is raised to `^8.23.2` and the `glob` override to `^15.0.5`. This closes GHSA-w7p6-25gg-jppr and
  GHSA-rx28-c24h-x234 (`ws` < 8.23.2), and GHSA-ph72-6qx5-m2gq, GHSA-c2rc-mfgr-7g6v and GHSA-hp5p-9wvv-f553 (`glob`).
  The last fix for GHSA-ph72 is in 15.0.5, so a `^14` override can't reach it.
- Update of `scripts/secret-scan.sh`: it now refuses a `.gitleaks.toml` that has lost the built-in rules. Without
  `useDefault = true` gitleaks has no rules, and every scan said "clean". Shepherd is repinned to `v0.13.6-rc17`.
- Secret gate from shepherd SH-075 (`scripts/secret-scan.sh`). The old pre-push hook ran `gitleaks --staged`, and nothing is
  staged at push time, so a committed secret passed. Now every pushed commit and every commit of a PR is scanned, and the
  nightly scans the full history, also when its tests fail. Shepherd is repinned to `v0.13.6-rc16`, whose fix agent may not edit the gate's files.

### Added

- Bundle gate (HRC-002): `make ci-branch` builds the Android and iOS JS bundles, so a dependency update that breaks
  the build fails its PR.
- `CLAUDE.md`: commands, layout, workflow and gotchas for Claude Code sessions.
- Dev-cycle docs chain (HRC-001): `docs/specs/CAPABILITIES.md`,
  `docs/stories/INDEX.md` + `docs/stories/HRC-001-dev-cycle-contract.md`,
  `docs/plan/HRC-001-dev-cycle-contract-plan.md`, and vendored
  `scripts/verify-traceability.sh` + `scripts/verify-index-status.sh` (fleet
  SH-013/SH-056 canonical implementations).
- `make check-docs` aggregate gate (`verify-traceability verify-index-status
verify-changelog`), wired into `PUSH_STEPS` and `ci-branch`.
- `make secret-scan-staged` (gitleaks staged scan) added to the commit tier.
- `scripts/verify-changelog.sh` (SH-063 fleet-standard) + `make
verify-changelog` target, wired into `PUSH_STEPS` and `ci-branch`, so
  pushes and PR CI assert the current `package.json` version is documented
  here.

### Changed

- Expo SDK 53 → 59 (HRC-002), with `expo-location`, `expo-sensors`, `expo-status-bar`, React 19.3.0, TypeScript 6.0 and
  Babel 7.29 at the versions SDK 59 expects. `app.json` drops `newArchEnabled` and `edgeToEdgeEnabled`, which are always
  on now, and sets the splash screen through the `expo-splash-screen` plugin.
- 2026-12-01: repin shepherd reusable workflows to v0.13.6-rc8 (a115904).
- 2026-12-07: repin shepherd reusable workflows to v0.13.6-rc10 (cfc330b).
- 2026-12-24: repin shepherd reusable workflows to v0.13.6-rc11 (8c6cbd9).
- 2026-12-24: repin shepherd reusable workflows to v0.13.6-rc12 (7d8db30).
  From this version on, the pin also selects shepherd's scripts.
- 2026-12-24: repin shepherd reusable workflows to v0.13.6-rc13 (0c524c4).
  Closes ways for a crafted fix diff to run code after the sandbox or get past the file and size limits (bboortz/shepherd#96).
- 2026-12-25: repin shepherd reusable workflows to v0.13.6-rc14 (af454e3).
  The auto-merge gates now judge an agent PR from trusted data: only version changes of npm packages
  already in use can merge on their own, everything else needs a human (bboortz/shepherd#99).
- 2026-12-25: bump version 1.1.15 → 1.1.16.
- 2026-12-24: bump version 1.1.14 → 1.1.15, the first release since the Expo
  upgrade. v1.1.13 and v1.1.14 cannot be built.
- 2026-12-24: bump version 1.1.13 → 1.1.14 so `ci-release` can promote `dev`
  (v1.1.13 is already tagged).
- 2026-12-07: bump version 1.1.12 → 1.1.13 so `ci-release` can promote the
  post-v1.1.12 `dev` commits (v1.1.12 was already tagged; re-tagging failed —
  #145).
- 2026-12-07: CI workflows move from Node 18 (EOL) to Node 22; expo >= 58
  requires Node >= 20 (`util.styleText`), which broke `ci-branch` on #151.
- `eas.json`: drop the `EXAMPLE_ENV: "example value"` that the EAS template set on every build profile. Nothing
  reads it.

### Security

- 2026-12-30: raise the exact `tar` override 8.0.5 → 8.2.3 (GHSA-q6pp-gp3x-fc7h, GHSA-qxp6-2fh7-hvwj and
  GHSA-4fq2-59rh-c7cw, two high; plus GHSA-q375-c72j-q2hj, low, which needs >= 8.2.1). Lockfile-only refresh of
  `minimatch` 11.0.10 → 11.0.31 inside the existing `^11.0.8` override (GHSA-p9q2-3w37-w9wr, moderate). Both are
  transitive: `tar` via eas-cli, `minimatch` via eslint, glob and the Expo tooling. Clears Dependabot alerts #193, #194 and #195; `npm audit` reports 0.

- 2026-12-29: raise the `node-forge` override to `^1.5.0` (GHSA-9qhm-wq3j-j774, high, plus two low alerts; resolves
  1.6.0) and add a `semver@^7` override to `^7.8.6` (GHSA-rfgr-cjwv-66j6, ReDoS, moderate). Both transitive via the
  Expo/EAS tooling; semver 6.x is untouched. Clears Dependabot alerts #188, #190, #191 and #192.

- 2026-12-05: bump `tar` 8.0.0 → 8.0.2 (GHSA-7c32-79xj-j3jp, #144); ships to
  `main` with v1.1.13.

- 2026-12-01: resolved 9 open Dependabot alerts on transitive npm deps by
  pinning `overrides` in `package.json` and regenerating
  `package-lock.json`: `ws` >= 8.23.0 (high), `glob` >= 14.0.6 (moderate),
  `minimatch` >= 11.0.8 (moderate), `ts-deepmerge` >= 8.0.0 (moderate),
  `uuid` >= 11.1.1 (moderate), `diff` >= 8.0.3 (low), `node-forge` >= 1.4.4
  (low). `npm audit` now reports 0 vulnerabilities.
- `shepherd-gates.yml` `resolve-pr`: PR label names and event fields now reach the
  script through `env:` instead of `${{ }}` pasted into `run:`, so a label name
  containing a quote can no longer inject shell into a job that holds the workflow
  token. The label check is now an exact match (a `not-shepherd-agent` label no
  longer counts), and the job runs with `pull-requests: read` only. Synced from
  bboortz/shepherd#98.

### Fixed

- `scripts/secret-scan.sh` no longer prints `tr: write error: Broken pipe` in CI and some hooks. The scan results were
  right. Shepherd is repinned to `v0.13.6-rc18`.
- The app can be built again. React Native 0.88+ and Expo 58 packages next to Expo SDK 53 broke Metro
  (`ERR_PACKAGE_PATH_NOT_EXPORTED`); v1.1.13 and v1.1.14 are affected.
- Grid locator: the extended square (characters 7–8) used the wrong cell size,
  so the last two digits were wrong for most positions and could exceed 9,
  producing a 9-character locator (e.g. New York gave `FN20xr193`). Now
  0.5′ lon × 0.25′ lat steps, 0–9 each.
- "Update Time" always showed ≈0 ms: it timed four string slices inside the
  location callback. Renamed to "Fix Latency" and now shows how old the GPS
  fix is when the app receives it (`Date.now() - pos.timestamp`).

### Removed

- `expo-status-bar` dependency. Nothing imports it: `App.tsx` never renders `<StatusBar>`, and no `app.json` plugin
  names it. It was left over from the Expo template.

## [v1.1.10]

### Security

- Bumped `cross-spawn` 7.0.6 -> 7.1.2, clearing a CRITICAL advisory
  (`fix/cross-spawn-critical-2026-12`, #132).
- Bumped stale `overrides` security pins to clear the cross-spawn CRITICAL
  and remaining HIGH advisories (`845381e`).
- `npm audit fix` pass closing 15/19 HIGH Dependabot alerts on transitive
  deps (`fix/deps-security-audit-2026-12`, #129).

### Changed

- Routine Dependabot dependency bumps (`@babel/core`, `eslint-config-prettier`,
  `@typescript-eslint/*`, `@types/react`, `expo-sensors`, `eas-cli`, `js-yaml`,
  `browserslist`, `@xmldom/xmldom`, `undici`, GitHub Actions `checkout`/
  `setup-node`) and several `shepherd-poc` automated dependency-fix commits.
- Re-pinned the shepherd reusable-workflow caller multiple times
  (v0.12.0-rc1 -> v0.13.6-rc2/rc3/rc4) as the shepherd fleet contract evolved.

## [v1.1.8] and earlier (summary)

### Added

- Adopted the shepherd dev-cycle contract (SH-018): `Makefile` contract
  targets (`build`, `test`, `hook-commit`, `hook-push`, `check`, `ci-branch`,
  `ci-patch`, `ci-release`, `ci-nightly`) aliasing the existing npm scripts
  (`npm run check` = `tsc --noEmit` + eslint), since HRC has no unit-test
  harness (#93).
- `feat(SH-042)`: added `hook-commit` / `hook-push` fleet-tier wrappers with
  `COMMIT_STEPS`/`PUSH_STEPS` (`prettier-check` / `check`) (#103).
- `.husky/pre-push` gate running `make check` (SH-033, #95).
- Gated `dev -> main` promotion workflow (`ci-release-promote`): fast-forward
  merge + `v<package.json.version>` tag (`feat/release-workflow`, #57).
- Migrated to the `bboortz/shepherd` reusable GitHub Actions workflow
  (SH-007/009/011), including dev-branch parity and pulling Shepherd's pilot
  gates (#44, #46, #54).
- Onboarded as a Shepherd PoC pilot repo, including the hybrid
  agent-bumps-manifest / script-regenerates-lockfile dependency-fix flow
  (#5, #8).
- Adopted the SH-059 gitleaks secret-scan pre-commit hook, later fixed for
  the `gitleaks-system` `pass_filenames` footgun (#116, #118).
- SHA-pinned all workflow `uses:` refs (SH-030, #94).

### Fixed

- Pinned `form-data` to 4.0.4 via `overrides` (#81, issue #80).
- Granted `issues:write` to the shepherd caller workflow to match the
  reusable workflow's requirements (#79).

### Security / Changed

- Many rounds of shepherd reusable-workflow re-pins
  (`404eafa`, `af904e2`, `d60e728`, `0.12.0-rc1`, `v0.13.6-rc2/rc3/rc4`) and
  routine Dependabot dependency bumps across the 1.1.x line, each promoted
  dev -> main with a matching `chore: bump version` release commit
  (e.g. 1.1.5 -> 1.1.6, 1.1.6 -> 1.1.7, 1.1.7 -> 1.1.8).

## [v1.1.0] - 2025-07-10

Initial tagged releases of the app.

## [v1.0.0] - 2025-07-10

First tagged release.
