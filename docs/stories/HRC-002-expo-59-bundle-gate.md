---
id: HRC-002
slug: expo-59-bundle-gate
status: in-progress
created: 2026-12-24
owner: @benni
---

# HRC-002 — Expo SDK 59 and a bundle gate

## 1. Who is the consumer?

The owner, who wants to build and publish the app, and anyone merging dependency updates.

## 2. When does the story fire?

On every PR to `dev`, and at the next EAS build.

## 3. What does success look like?

The app builds again, and a dependency update that breaks the build fails its PR.

## 4. How urgent?

High. `dev`, v1.1.13 and v1.1.14 cannot be built: single dependency updates moved React Native to 0.89 and the Expo
packages to 58 while Expo itself stayed at SDK 53. CI stayed green, because it only linted and type-checked.

## 5. Happy path

`make ci-branch` type-checks, lints and builds the Android and iOS bundles.

## 6. Edge cases / failure modes that matter

- A single `expo-*` or React Native major bump: the bundle step or the version check fails.
- Native code: the gate builds JavaScript only. EAS still proves the native build.

## 7. Out of scope

- A unit-test suite.
- Removing `eas-cli` from the dependencies, which `expo-doctor` recommends.

## 8. Acceptance

- `ci-branch` builds bundles for both platforms.
- Expo and its packages share one SDK major.
- `app.json` has no fields that SDK 59 rejects.

Test: `test/acceptance/test_HRC_002_bundle_gate.sh`.

## 9. Capabilities delivered or extended

- `dev-cycle.bundle-gate` (new)

Plan: [`docs/plan/HRC-002-expo-59-bundle-gate-plan.md`](../plan/HRC-002-expo-59-bundle-gate-plan.md).
