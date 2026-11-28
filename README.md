# Taycan Companion Concept

> **Unofficial concept made for a job interview, not affiliated with Porsche.** "Porsche", "Taycan" and "Macan" are trademarks of Dr. Ing. h.c. F. Porsche AG. This repository contains no Porsche fonts, icons, crests or logos, and no real vehicle data.

An EV companion app for iPhone and iPad, written in Swift 6 and SwiftUI by [Rafael Escaleira](https://github.com/byescaleira) for an iOS Engineer interview at Porsche Digital Barcelona. It is also a working example of building an app with AI agents through a structured, spec-first process (SPDD).

The Vehicle tab shows the battery, the estimated range, the lock and plug state, the cabin temperature, the odometer and the tire pressures of two sample cars, a Taycan 4S and a Macan 4 Electric. The data comes from a REST API that is simulated inside the app, so you can also switch the network to slow, offline or failing and see how the app copes.

## What the job asks for, and where it is

| Requirement | Where to look |
| --- | --- |
| Swift 6 with strict concurrency | Swift 6 language mode everywhere, zero warnings. Domain types are `Sendable` value types, the offline cache is an `actor` ([`VehicleSnapshotCache`](TaycanCompanionKit/Sources/TaycanCompanionData/Vehicles/VehicleSnapshotCache.swift)), models are `@MainActor @Observable` ([`VehicleModel`](TaycanCompanionKit/Sources/FeatureVehicle/VehicleModel.swift)), and shared mutable state sits behind a `Mutex`. The single concurrency escape hatch is documented in [ADR 0007](docs/adr/0007-nonisolated-unsafe-capture-in-the-mock-url-protocol.md). |
| SwiftUI | Every screen. Logic lives in the model, and views only draw ([`FeatureVehicle`](TaycanCompanionKit/Sources/FeatureVehicle)). |
| Modular architecture with SPM | A thin app target over the [`TaycanCompanionKit`](TaycanCompanionKit/Package.swift) package, with one target per feature. Features never import each other ([architecture](docs/architecture.md)). |
| REST / BFF networking | [`HTTPVehicleRepository`](TaycanCompanionKit/Sources/TaycanCompanionData/Vehicles/HTTPVehicleRepository.swift) uses `URLSession` with `async`/`await`, `Codable` DTOs and typed errors against a versioned BFF (`/api/v1`), served by a [`URLProtocol`](TaycanCompanionKit/Sources/TaycanCompanionMock/MockBFFProtocol.swift) with latency and failure scenarios ([ADR 0005](docs/adr/0005-simulated-bff-for-vehicle-data.md)). |
| Testing | Swift Testing across the domain, the networking, the cache and the models: [`TaycanCompanionKit/Tests`](TaycanCompanionKit/Tests). Snapshot and UI tests come in phase 4. |
| CI/CD | [GitHub Actions](.github/workflows/ci.yml) runs lint, project generation, the build, the test suite and the audit on every pull request. |
| XcodeGen | The Xcode project is generated from [`project.yml`](project.yml) by a pinned, checksum-verified XcodeGen, and the `.xcodeproj` is not committed ([ADR 0003](docs/adr/0003-github-actions-and-xcodegen-instead-of-xcode-cloud.md)). |
| SwiftLint and formatting | Strict SwiftLint ([`.swiftlint.yml`](.swiftlint.yml)) and Apple's `swift-format`, which fills the role of SwiftFormat without an extra dependency. |
| Accessibility | VoiceOver reads the battery hero as one sentence, layouts adapt up to the largest accessibility text sizes, Reduce Motion is respected, and the colors pass WCAG AA (checked in [tests](TaycanCompanionKit/Tests/TaycanCompanionDesignSystemTests/ConceptColorTests.swift)). |
| Localization | One string catalog in 10 languages (en, pt-BR, es, de, fr, it, ja, ko, zh-Hans, ru). Units follow the locale: km or mi, °C or °F, bar or psi. |
| AI with agents and skills | See "How this was built" below. |

## Running it

Requirements: macOS with Xcode 27 (Xcode 26.6 also builds it, which is what CI uses). XcodeGen, SwiftLint and the simulator tooling are fetched by the scripts.

```sh
scripts/generate.sh
open TaycanCompanion.xcworkspace
```

Run the `Production` scheme on an iPhone or iPad simulator. From the command line:

```sh
scripts/build.sh Debug ios
scripts/test.sh
scripts/lint.sh
```

To see the failure states, go to Settings › Demo › Network and choose "Slow", "Offline" or "Server error", then pull to refresh on the Vehicle tab.

### Porsche fonts (optional, never committed)

The Porsche Next typeface is a "Porsche Design System Asset", and [its license](https://designsystem.porsche.com/v3/license) only allows its use in projects made for Porsche, with no redistribution. This repository never includes or downloads it. If you are licensed to use it, put the `PorscheNext*.otf` files in `Assets/Porsche/Fonts/` (ignored by git) and run `scripts/generate.sh` again. Without that folder, the app uses the system font ([ADR 0002](docs/adr/0002-porsche-inspired-visual-without-porsche-assets.md)).

## How this was built

The app was written by Claude Code agents, directed and reviewed by me, through **SPDD (Structured-Prompt-Driven Development)**, based on [open-spdd](https://github.com/gszhangwei/open-spdd). The rule is that the prompt is part of the delivery: before any code is written, every change has a written analysis and a structured prompt (the REASONS Canvas) that I approve. The code is then generated operation by operation from that canvas, reviewed against it, and the canvas is kept in sync with the code afterwards.

1. **Brief and constitution.** [`docs/brief.md`](docs/brief.md) states the problem and the audience. [`docs/constitution.md`](docs/constitution.md) lists the rules every change must follow: architecture, zero warnings, Swift Testing, accessibility, ten languages and the licensing limits.
2. **Roadmap.** [`docs/roadmap.md`](docs/roadmap.md) splits the demo into four phases.
3. **Analysis.** For phase 1, [the analysis](spdd/analysis/TCC-001-202611281410-[Analysis]-foundation-vehicle-status.md) covers what and why, with no code: domain concepts, an experience map with every screen state drawn by a UX agent, decisions and risks. It ends with the questions only I could answer (platforms, the public repository).
4. **REASONS Canvas.** [The canvas](spdd/prompt/TCC-001-202611281410-[Feat]-foundation-vehicle-status.md) has seven sections: Requirements written as Given/When/Then with the exact UI text, Entities, Approach, Structure, ordered Operations, Norms, and Safeguards (what the AI must not do). No code was written before I approved it.
5. **Decisions.** Anything that outlives a single change becomes an ADR in [`docs/adr/`](docs/adr/README.md). The Porsche-inspired look without Porsche assets, GitHub Actions with XcodeGen, trimming the template, the simulated BFF and iPhone/iPad only are all recorded there.
6. **Generation and review.** Agents generate one operation at a time, following the build, lint and test ladder. Then reviewer agents check the whole diff once: the canvas reviewer for drift between intent and code, plus code, UI and accessibility reviewers. Each phase lands through a pull request with the evidence attached.

The process rules live in [`AGENTS.md`](AGENTS.md), and the plugin that drives them is [`byescaleira-workspace`](https://github.com/byescaleira/byescaleira-workspace).

## Status

| Phase | Delivers | State |
| --- | --- | --- |
| 1 | Foundation and vehicle status: XcodeGen, GitHub Actions, design system, simulated BFF with cache, Vehicle tab | In progress |
| 2 | Charging: start and stop, schedule, time to full, Live Activity | Planned |
| 3 | Trips and nearby chargers | Planned |
| 4 | Snapshot and UI tests, accessibility audit, screenshots, 1.0.0 | Planned |

The sample figures are close to the values Porsche publishes, but they are illustrative and not official data.
