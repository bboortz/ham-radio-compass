# HRC — Dev-cycle contract (SH-014 umbrella; onboarded via SH-018 2026-11-22).
#
# HRC is a React Native/Expo app — no unit-test harness today. Contract
# targets alias the npm scripts that exist (`npm run check` = tsc + lint).
# Full Expo builds happen via EAS (`eas-build.yml`), not in-band here.
#
# Budgets (SH-014):
#   ci-branch  ≤ 5 min   ci-patch ≤ 5 min   ci-release ≤ 15 min   ci-nightly ∞

.PHONY: build bundle test test-affected smoke release-artifacts \
        prettier-check hook-commit hook-push check verify-changelog \
        secret-scan-staged check-docs verify-traceability verify-index-status \
        ci-branch ci-patch ci-release ci-release-promote ci-nightly

build:  ## tsc + lint (EAS owns the device builds; `bundle` proves the JS builds)
	npm run check

bundle:  ## HRC-002 — build the Android and iOS JS bundles, as EAS does
	npm run bundle

test:  ## no unit-test harness today; `check` stands in (SH-018)
	npm run check

test-affected: test  ## full-run alias (HRC has no module graph yet)

prettier-check:  ## SH-042 — prettier format check (commit-stage step)
	npx prettier . --check

# ---------------------------------------------------------------------------
# SH-042 — fleet-wide hook-commit / hook-push tier wrappers.
# Each tier name means the same thing on every fleet repo; step contents stay
# repo-native. HRC mapping: COMMIT_STEPS = prettier-check, PUSH_STEPS = check
# (alias for `npm run check` = tsc + eslint).
# Budgets: hook-commit ~15 s, hook-push ~2 min. See shepherd
# docs/plan/IDEAS-dev-workflow-contract-v3.md for the fleet mapping.
# ---------------------------------------------------------------------------
COMMIT_STEPS ?= prettier-check secret-scan-staged
PUSH_STEPS   ?= check check-docs

hook-commit: $(COMMIT_STEPS)
hook-push:   $(PUSH_STEPS)

check:  ## alias for `npm run check` (tsc + eslint) — used by PUSH_STEPS
	npm run check

verify-changelog:  ## SH-063 fleet-standard: current version documented in CHANGELOG.md
	@sh scripts/verify-changelog.sh

secret-scan-staged:  ## SH-065 fleet-standard: gitleaks scan of staged content
	@command -v gitleaks >/dev/null 2>&1 || { echo "secret-scan-staged: gitleaks not installed — https://github.com/gitleaks/gitleaks#installing"; exit 1; }
	@gitleaks git . --staged --redact --no-banner

verify-traceability:  ## SH-013 fleet-standard: CAPs ↔ test ↔ story links
	@sh scripts/verify-traceability.sh

verify-index-status:  ## SH-056 fleet-standard: INDEX row status == story frontmatter
	@sh scripts/verify-index-status.sh

check-docs: verify-traceability verify-index-status verify-changelog  ## SH-055 fleet docs gate

smoke: test  ## 5-min post-merge smoke alias

release-artifacts:  ## no-op — EAS produces artifacts out-of-band
	@true

ci-branch: build test bundle check-docs  ## 5-min PR gate (tsc + lint + bundles + docs chain)

ci-patch: smoke  ## post-merge smoke

# ci-release-promote: FF dev → main + tag v<package.json.version> (SH-029 pattern,
# adapted to HRC's package.json version source). Runs only on `dev`.
ci-release-promote:
	@current=$$(git branch --show-current); \
	 [ "$$current" = "dev" ] || { echo "ci-release-promote must run on 'dev', got '$$current'"; exit 1; }
	@version=$$(node -p "require('./package.json').version"); \
	 echo "SH-029 promote: dev → main as v$$version"; \
	 git fetch origin main && \
	 git checkout main && \
	 git merge --ff-only origin/dev && \
	 git tag "v$$version" HEAD && \
	 git push origin main && \
	 git push origin "v$$version" && \
	 git checkout dev

ci-release: ci-release-promote  ## FF dev → main + tag (SH-029); EAS deploys continue via eas-build.yml
	@echo "ci-release: EAS device artifacts continue via .github/workflows/eas-build.yml"

ci-nightly: build test  ## slow lane — same as ci-branch for now; prettier check-only
	npx prettier . --check
