# 0004. Trim the template to the demo scope

- **Status:** Accepted
- **Date:** 2026-11-28
- **Change:** [`TCC-001`](../../spdd/prompt/TCC-001-202611281410-[Feat]-foundation-vehicle-status.md)

## Context

`bin/new-app` delivers a complete store product: subscription and store (StoreKit, `TaycanCompanion.storekit`, `TaycanCompanionStoreTests`, `Production` and `Sandbox` schemes), SwiftData with CloudKit (`iCloud.taycancompanion`), remote flags and forced update read from public CloudKit, a public site, an encrypted bridge and an admin panel on the VPS, App Store texts and media, and the `Item` example with an App Intent. Taycan Companion Concept is a demo app for an interview: it does not go to the store, has no account and no personal data, and whoever reads the repository judges what they see. Code that never runs weighs on reading, on the build and on CI. On 2026-11-28 Rafael asked that what does not serve the demo be turned off or left out of scope, with the decision recorded; Fiscal's standard (`monetization.md`, "Free app, no StoreKit") already shows how to remove the store.

## Decision

Remove from the repository, in phase 1, in one commit:

- **Store and subscription:** `TaycanCompanion.storekit`, `StoreKit.xctestplan`, the `TaycanCompanionStoreTests` target, the `Sandbox` scheme, `scripts/store-test.sh`, `scripts/sandbox-tester.py`, `docs/subscription-sandbox.md`, the purchase script in `docs/validation.md` and their permissions in `.claude/settings.json`. There is no Pro and no gate.
- **iCloud and CloudKit:** the iCloud, CloudKit, ubiquity and `aps-environment` entitlements; `TaycanCompanionDatabase+CloudSchema`, `CloudKitFlagSource`, `CloudKitAppReleaseSource`. `FeatureFlags` keep only the local values.
- **Forced update:** `AppUpdateModel`, `UpdateHoldModel`, `UpdateRequiredScreen`, the `Update/` domain and `docs/force-update.md` (without a store, there is no version to block).
- **Web, bridge and admin:** `site/`, `bridge/`, `admin/`, `docs/web.md`, `docs/web-test-vector-v2.json`, `docs/admin.md`, `scripts/site-server.mjs`, `scripts/site-i18n.py`, `scripts/web-vector.mjs`, the `site` configuration in `.claude/launch.json` and the `web` and `admin` steps of `scripts/verify.sh`.
- **Apple store:** `docs/app-store/`, `scripts/asc.py`, `scripts/store-media.py`.
- **Template example:** `Item`, `ItemRepository`, `ItemEntity`, `SwiftDataItemRepository`, `ShowcaseData`, the whole `FeatureHome`, the `NewItemIntent` and its shortcut, and the example's `Route`s and text keys.
- **Local database:** `TaycanCompanionDatabase` and the SwiftData schema leave while no phase stores data in a database; the last state read for each car stays in a local JSON file (ADR [0005](0005-simulated-bff-for-vehicle-data.md)). If a future phase needs SwiftData, it comes back by ADR, without CloudKit.

Keep: the package architecture (Domain, Data, DesignSystem, Resource, FeatureCore, features, AppShell), Settings (Appearance, Language, Guides, About), the guides with Lottie, the local `FeatureFlags`, the deep links, the 10 languages, the lint, the audit and the scripts for build, test, formatting, icons, animations and simulator.

## Consequences

- The repository shows only what runs; build and CI get shorter; the privacy label is "Data Not Collected" with no effort, because nothing leaves the device.
- No device signing with iCloud: the app installs on the iPhone with any development profile, and CI builds without signing.
- `.byescaleira-sdd.json` loses the `AppShortcuts.xcstrings` catalog if the shortcut goes, and the `TaycanCompanionStoreTests` folder leaves `.swiftlint.yml`; `AGENTS.md`, `CLAUDE.md`, `README.md`, `docs/architecture.md`, `docs/validation.md` and `docs/backlog.md` change in the same commit.
- The constitution, rules 9 (CloudKit schema deploy, site and VPS) and 13 (store version tag), changes in the same commit that accepts this ADR.
- Everything that leaves stays in git history (template initial commit) for whoever wants to see it.

## Alternatives considered

- **Leave everything and turn it off by flag:** whoever reads the repository would see a finance app with a store, web and admin underneath a car app.
- **Recreate the app without the template:** it would lose the design system, the scripts, the audit and the history of the process, which are part of what the demo shows.
- **Keep SwiftData for the cache:** a database with a versioned schema to store two readings is weight without gain; the local JSON is enough and swappable.
