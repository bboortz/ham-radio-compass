# ham-radio-compass — Claude Instructions

Expo / React Native app for radio amateurs: compass heading from the magnetometer, live GPS position and the
8-character Maidenhead grid locator. The whole app is `App.tsx`.

## Commands

```sh
npm ci                # install; .npmrc sets legacy-peer-deps on purpose
make check            # eslint + tsc --noEmit
make prettier-check   # formatting; fix with `npm run format`
make bundle           # build the Android and iOS JS bundles
make check-docs       # story, capability and changelog links
make ci-branch        # everything the PR gate runs
npm start             # Expo dev server
```

There is no unit-test suite: `make test` is lint plus typecheck. CI also builds the JS bundles, but a green run does
**not** prove that the native build works or that the app runs on a device. Say so in the PR when a change affects
runtime behaviour.

## Layout

```
App.tsx                   the app: sensors, locator maths, UI, styles
app.json, eas.json        Expo and EAS build config
docs/stories/, docs/plan/ one story and one plan per observable change (HRC-NNN)
docs/specs/               CAPABILITIES.md, linked to tests by verify-traceability
test/acceptance/          shell tests for the dev-cycle contract
```

## Git workflow

- Branch off `dev`; PRs target `dev`, merged with a merge commit. `main` is promoted by CI only.
- Conventional commits: `<type>[(<scope>)]: <description>`.
- Add a line under `## [Unreleased]` in `CHANGELOG.md`. The version lives in `package.json`.
- Hooks: `make hook-commit` before a commit, `make hook-push` before a push.

## Gotchas

- **Expo SDK, React Native and `expo-*` packages move together.** Do not take a single major bump because CI is
  green; run `npx expo install --check` for the matching versions. Major upgrades are the owner's decision.
- **`overrides` in `package.json` are security pins.** Do not remove or lower one without checking its advisory in
  `CHANGELOG.md`.
- **Prettier checks Markdown too**, so run `npm run format` after editing docs.
- **Device builds run on EAS**, not in this repo's PR gate.

## Do not

- Commit signing keys, `.env` files or credentials. The repo is public.
- Edit `.github/workflows/` or `.shepherd.yml` as part of another change: Shepherd relies on both.
