# Decisions (history)

History of the decisions taken before the ADRs, in order. This file receives no new entries: each new decision becomes an ADR in [adr/](adr/README.md) ([0001](adr/0001-record-architecture-decisions.md) explains why). The entries below stay valid until an ADR supersedes them.

## 2026-11-28: creation of TaycanCompanion

- **Structure of the `byescaleira-sdd` template.** Thin Xcode project with a synchronized folder, `TaycanCompanionKit` package with one target per feature (`FeatureHome`, `FeatureGuides`, `FeatureSettings`), `FeatureCore` for what is shared and `AppShell` as the only point that knows all of them. It is Cashly's shape, so each new app comes out the same.
- **iOS, iPadOS, macOS and visionOS 27** with the same code, Swift 6 and `ENABLE_DEBUG_DYLIB = NO` (App Intents register in Debug).
- **Data in SwiftData with CloudKit** in the `iCloud.taycancompanion` container, off on the simulator, in its own `TaycanCompanion.store` file in the app's Application Support; the `group.com.byescaleira` App Group is shared with the other apps and stays only for the portrait and the widgets' `UserDefaults`.
- **Full design system** copied from Cashly, with tokens required by the lint; no circular rings, toolbar without `.fill`, emphasis in Bricolage Grotesque and body in SF Pro (in place of `.fontDesign(.rounded)`, since 2026-10-26).
- **Ten languages** (en, pt-BR, es, de, fr, it, ja, ko, zh-Hans, ru) in a single catalog, all translated.
- **`Item` as a vertical example** (domain, data, Home, editor and tests) to show the complete path; it is replaced by the first real entity.
- **No widget, subscription or onboarding at the start.** They enter when the product asks, following the skill's references (`platform-integrations.md`, `monetization.md`, `onboarding-and-guides.md`).
- **Store-ready from the start.** Forced update (`AppRelease` in CloudKit's public database, `AppUpdateModel`, `UpdateHoldModel`, a blocking screen with Update and Export data, `app-release.json` cache; see `force-update.md`), what's new in Settings › About (`ReleaseNote`, `WhatsNewScreen`), showcase mode `-taycancompanion.developer.showcase YES` only in Debug, the CloudKit schema initializer (`-TaycanCompanionInitializeCloudSchema`, device only) and the "New Item" shortcut with the phrases in `AppShortcuts.xcstrings`.
- **Store prepared, without subscription code.** `TaycanCompanion.storekit` with the "TaycanCompanion Pro" group (monthly and annual, annual at level 1, 7 days free) tied to the `Production` scheme; `Sandbox` scheme without it; `TaycanCompanionStoreTests` target hosted by the app, with the `StoreKit` plan, checking the catalog (`scripts/store-test.sh`). `FeatureStore` enters following `monetization.md`.
- **Interface tests in XCTest** in the `TaycanCompanionUITests` target (`nonisolated` isolation, the only place without Swift Testing), with one launch test; `scripts/ui-test.sh`.
- **`scripts/audit.sh` skips** while the package does not have the `TaycanCompanionAudit` executable (recipe in `tooling-and-ci.md`).
- **Audit exceptions (`.byescaleira-sdd.json › allow`).** `literal-color` holds in `TaycanCompanionDesignSystem`, where the colors are defined, and in `TaycanCompanionDesignSystemTests`, which tests `Color(hex:)` with color strings; `foreign-localization` holds in `TaycanCompanionDomain/Localization`, which implements `String(appLocalized:)`.
