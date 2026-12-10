<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/readme/header-dark.svg">
  <img src="docs/readme/header-light.svg" alt="Taycan Companion Concept. An unofficial EV companion for iPhone and iPad" width="100%">
</picture>

<p align="center">
<a href="https://github.com/byescaleira/taycan-companion/tags"><img alt="Version" src="https://img.shields.io/github/v/tag/byescaleira/taycan-companion?label=version&color=62626a&labelColor=232227"></a>
<a href="https://github.com/byescaleira/taycan-companion/actions"><img alt="Build" src="https://img.shields.io/github/actions/workflow/status/byescaleira/taycan-companion/ci.yml?label=build&labelColor=232227"></a>
<img alt="Platforms" src="https://img.shields.io/badge/platforms-iOS%20%7C%20iPadOS-62626a?labelColor=232227">
<img alt="Swift" src="https://img.shields.io/badge/swift-6-F05138?labelColor=232227&logo=swift&logoColor=white">
<img alt="License" src="https://img.shields.io/badge/license-all%20rights%20reserved-62626a?labelColor=232227">
</p>

<p align="center">
An unofficial EV companion concept for iPhone and iPad, in Swift 6 and SwiftUI.<br>
Battery, charging, trips and chargers for two sample cars, from a REST API simulated inside the app.
</p>

<p align="center">
<a href="#-status">Status</a> · <a href="#-screenshots">Screenshots</a> · <a href="#-features">Features</a> · <a href="#-getting-started">Getting started</a> · <a href="#-documentation">Documentation</a> · <a href="#-license">License</a>
</p>

> **Unofficial concept made for a job interview, not affiliated with Porsche.** The app uses no real vehicle data.

## <picture><source media="(prefers-color-scheme: dark)" srcset="docs/readme/mark-dark.svg"><img src="docs/readme/mark-light.svg" alt="" width="24"></picture> Status

Version 1.0.0 of the demo, tagged on 2026-12-01. It is a concept: it runs in the simulator or on your own iPhone, and it is not on the App Store or TestFlight.

| | |
| --- | --- |
| Platforms | iOS and iPadOS 26 or later, iPhone and iPad |
| Built with | Swift 6 with strict concurrency, SwiftUI, Swift Package Manager, MapKit, Swift Charts, ActivityKit, WidgetKit, App Intents |
| Tooling | XcodeGen, GitHub Actions, SwiftLint, swift-format, Swift Testing, XCUITest, swift-snapshot-testing |
| Languages | English, Brazilian Portuguese, Spanish, German, French, Italian, Japanese, Korean, Simplified Chinese and Russian |
| Data | Sample data for a Taycan 4S and a Macan 4 Electric. Close to published figures, but illustrative |

## <picture><source media="(prefers-color-scheme: dark)" srcset="docs/readme/mark-dark.svg"><img src="docs/readme/mark-light.svg" alt="" width="24"></picture> Screenshots

| Vehicle | Charging | Trips | Map | Can I make it? |
| --- | --- | --- | --- | --- |
| ![Vehicle](docs/screenshots/iphone-vehicle-light.png) | ![Charging](docs/screenshots/iphone-charging-light.png) | ![Trips](docs/screenshots/iphone-trips-light.png) | ![Map](docs/screenshots/iphone-map-light.png) | ![Can I make it?](docs/screenshots/iphone-reach-light.png) |

| Dark mode | iPad: trips with the detail beside | iPad: list and map side by side |
| --- | --- | --- |
| ![Vehicle in dark mode](docs/screenshots/iphone-vehicle-dark.png) | ![Trips on iPad](docs/screenshots/ipad-trips-light.png) | ![Map on iPad](docs/screenshots/ipad-map-light.png) |

The UI tests generate these captures in CI (`ShowcaseCaptureTests`). They are not taken by hand.

## <picture><source media="(prefers-color-scheme: dark)" srcset="docs/readme/mark-dark.svg"><img src="docs/readme/mark-light.svg" alt="" width="24"></picture> Features

- **Vehicle.** Battery, estimated range, lock and plug state, cabin temperature, odometer and tire pressures, with a menu to switch between the two cars.
- **Charging.** Start and stop charging, see the time to the charge limit, and schedule a departure time. A Live Activity follows the charge on the Lock Screen and in the Dynamic Island, with a Stop button.
- **Trips.** The drives of the last 30 days with their consumption, a chart and the detail of each trip.
- **Map.** Sample public chargers near the car, on a map and in a list, with the time to 80% at each one. "Can I make it?" checks a destination and suggests a charging stop when the car can't reach it.
- **Demo controls.** Settings › Demo switches the network to slow, offline or failing, and speeds time up to watch a whole charge.
- **Units and access.** Units follow the locale (km or mi, °C or °F, bar or psi). Layouts adapt up to the largest accessibility text sizes, and Reduce Motion is respected.

## <picture><source media="(prefers-color-scheme: dark)" srcset="docs/readme/mark-dark.svg"><img src="docs/readme/mark-light.svg" alt="" width="24"></picture> Getting started

You need macOS with Xcode 27. CI builds with the newest Xcode on the `macos-26` runner. The scripts fetch XcodeGen and SwiftLint.

1. Generate the project and open the workspace:

```sh
scripts/generate.sh
open TaycanCompanion.xcworkspace
```

2. Run the `Production` scheme on an iPhone or iPad simulator.
3. From the command line, build, test and lint:

```sh
scripts/build.sh Debug ios
scripts/test.sh
scripts/lint.sh
```

To see the failure states, go to Settings › Demo › Network, choose "Slow", "Offline" or "Server error", and pull to refresh. To watch a whole charge, set Settings › Demo › Speed to "Fast", pick a charger for the Macan, and start charging on the Charging tab.

The Porsche Next typeface is never included or downloaded: [its license](https://designsystem.porsche.com/v3/license) only allows it in projects made for Porsche. If you hold that license, put the `PorscheNext*.otf` files in `Assets/Porsche/Fonts/` (ignored by git) and run `scripts/generate.sh` again. Without them, the app uses the system font.

## <picture><source media="(prefers-color-scheme: dark)" srcset="docs/readme/mark-dark.svg"><img src="docs/readme/mark-light.svg" alt="" width="24"></picture> Documentation

The app was built by AI agents through SPDD (Structured-Prompt-Driven Development, based on [open-spdd](https://github.com/gszhangwei/open-spdd)): every change has a written analysis and an approved REASONS Canvas before any code, then a review against that canvas and a pull request.

| Document | What it holds |
| --- | --- |
| [Docs index](docs/README.md) | Every document in `docs/` |
| [Brief](docs/brief.md) | The problem, the audience and the scope of the demo |
| [Roadmap](docs/roadmap.md) | The four phases up to 1.0.0 |
| [Architecture](docs/architecture.md) | The thin app target, the `TaycanCompanionKit` package with one target per feature, and CI |
| [Decisions](docs/adr/README.md) | Architecture decision records; [ADR 0002](docs/adr/0002-porsche-inspired-visual-without-porsche-assets.md) explains the look without Porsche assets |
| [Changes](spdd/README.md) | Analyses, canvases and reviews of each phase |
| [Changelog](CHANGELOG.md) | What each version changed |
| [Agents](AGENTS.md) | Rules for coding agents |

The documents in `docs/` are in English. The change history in `spdd/`, the evidence records and `AGENTS.md` stay in Brazilian Portuguese, as they were written.

## <picture><source media="(prefers-color-scheme: dark)" srcset="docs/readme/mark-dark.svg"><img src="docs/readme/mark-light.svg" alt="" width="24"></picture> License

No license yet. All rights reserved.

"Porsche", "Taycan" and "Macan" are trademarks of Dr. Ing. h.c. F. Porsche AG, used here only to name the concept and its sample cars. This project is not affiliated with, endorsed by or sponsored by Porsche.

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/readme/footer-dark.svg">
  <img src="docs/readme/footer-light.svg" alt="byescaleira" width="100%">
</picture>

<p align="center"><sub>Part of <a href="https://byescaleira.com">byescaleira</a></sub></p>
