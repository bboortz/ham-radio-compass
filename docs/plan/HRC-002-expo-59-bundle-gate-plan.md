# Plan — HRC-002 Expo SDK 59 and a bundle gate

Story: [HRC-002](../stories/HRC-002-expo-59-bundle-gate.md)

## Scope

- Expo 59 with the package versions `expo install --check` asks for.
- `npm run bundle`, `make bundle`, and `bundle` in `ci-branch`.
- `app.json`: remove `newArchEnabled` and `edgeToEdgeEnabled`; move `splash` to the `expo-splash-screen` plugin.

## Alternatives rejected

- **Downgrade to the SDK 53 set** (React Native 0.79, Expo packages 18/14/2): undoes months of updates and leaves the app
  six SDKs behind.
- **Only bump `expo`**, as Dependabot does: it bundles, but leaves the companion packages one major behind.

## Rollout

The owner merges after trying the app on a phone. Then release and start the EAS build.
