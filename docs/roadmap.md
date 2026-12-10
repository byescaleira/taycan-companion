# Roadmap

What Taycan Companion Concept delivers up to the demo's 1.0, in four phases. The why is in the [brief](brief.md), the rules in the [constitution](constitution.md) and the decisions in [adr/](adr/README.md); each phase becomes a change in [spdd/](../spdd/README.md), with its own analysis, canvas and ID, and what does not fit in a phase goes to the [backlog](backlog.md).

## Where the app is

- **Already has (template, phase 0):** `TaycanCompanionKit` package with one target per feature, design system, Settings (Appearance, Language, Guides, About), guides with Lottie, local flags, deep links, ten languages, strict lint, audit and build and test scripts.
- **Does not have yet:** no car screen, no vehicle data, no network, no CI on GitHub; the Xcode project is committed and the look is the byescaleira magenta with Bricolage.
- **Left over from the template:** store and subscription, CloudKit, forced update, site, bridge, admin and the `Item` example, which phase 1 removes (ADR [0004](adr/0004-trim-template-to-demo-scope.md)).

## Axes

- **Technical foundation (phase 1):** XcodeGen and GitHub Actions (ADR [0003](adr/0003-github-actions-and-xcodegen-instead-of-xcode-cloud.md)), trimmed template, design system inspired by the PDS (ADR [0002](adr/0002-porsche-inspired-visual-without-porsche-assets.md)), simulated BFF with `URLSession`, `Codable`, `actor` and cache (ADR [0005](adr/0005-simulated-bff-for-vehicle-data.md)), README with the SPDD process.
- **Car and battery (phase 1):** the Vehicle screen with charge, range, state and details of the Taycan 4S and the Macan 4 Electric, with the loading, stale data, error and offline states.
- **Charging (phase 2):** start and stop, schedule (departure time and charge limit), time to full by a simple charging curve, and the Live Activity with the Dynamic Island.
- **Trips and chargers (phase 3):** recent trips with consumption, nearby chargers on the map (MapKit) and "can I make it?" with the current range; sample data or a public API, decided in the phase 3 analysis.
- **Quality and showcase (phase 4):** snapshot and interface tests in CI, accessibility audit of the screens with the fixes, own icon, captures in the README and version `1.0.0` on `main`. No Fastlane ([ADR 0011](adr/0011-no-fastlane-in-the-demo.md)).

## Phases

| Phase | Delivery | Technology | Size | Change | Status |
| --- | --- | --- | --- | --- | --- |
| 0 | Template base: structure by feature, design system, Settings, guides, flags, deep links, ten languages, lint, scripts | `byescaleira-workspace` template | S | none | done |
| 1 | Foundation and car state: XcodeGen, GitHub Actions, trimmed template, design system inspired by the PDS, simulated BFF with cache, Vehicle screen and car switching, README | XcodeGen, GitHub Actions, strict Swift 6, SwiftUI, `URLSession`, `URLProtocol`, Swift Testing | M (foundation phase) | `TCC-001` | delivered ([PR #1](https://github.com/byescaleira/taycan-companion/pull/1)) |
| 2 | Charging: start and stop, schedule, time to full, Live Activity and Dynamic Island | ActivityKit, WidgetKit (extension in `project.yml`), App Intents | M | `TCC-002` | delivered ([PR #2](https://github.com/byescaleira/taycan-companion/pull/2)) |
| 3 | Trips and chargers: recent trips, chargers map, range to the destination | MapKit, Swift Charts, fixtures in the BFF (no Core Location, ADR 0009) | M | `TCC-003` | delivered ([PR #3](https://github.com/byescaleira/taycan-companion/pull/3)) |
| 4 | Quality and showcase: snapshot and UI tests in CI, accessibility, icon, captures, `1.0.0` | Swift Testing, XCUITest, swift-snapshot-testing (ADR 0010), no Fastlane (ADR 0011) | M | `TCC-004` | delivered ([PR #4](https://github.com/byescaleira/taycan-companion/pull/4)) |

Each phase starts with a new analysis, only after the previous one is merged into `development` by the PR and with Rafael's ok.

## What stays with Rafael

- The ok of each canvas before the code.
- Installing on his iPhone for the visual verification and for the interview.
- If he has the license, putting Porsche Next in `Assets/Porsche/Fonts/` on his machine; never in git.
- The merge to `main` and the `v1.0.0` tag at the end of phase 4.

## Suggested order

| Phase | Delivery | Why |
| --- | --- | --- |
| 1 | Foundation and car state | Without CI, generated project and BFF, no following phase holds up; the Vehicle screen already gives something to show |
| 2 | Charging and Live Activity | It is the most "Porsche" screen of the demo and the one that shows concurrency the most (state that changes over time) |
| 3 | Trips and chargers | It uses the range and the charge from phases 1 and 2; it is the most optional if the deadline tightens |
| 4 | Quality and showcase | It closes the job items that are missing (snapshot, UI tests, Fastlane) and leaves the repository ready to show |

## After 1.0

- Mac and visionOS, if Rafael asks (new ADR, ADR [0006](adr/0006-iphone-and-ipad-only.md)).
- Home screen widgets and Control Center controls.
- Lock and unlock, remote climate control.
