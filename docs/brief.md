# Taycan Companion Concept brief

One page with the problem, the audience, the promise, the name and the alternatives of a demo app, not a store product. The phases are in the [roadmap](roadmap.md), the rules in the [constitution](constitution.md) and the decisions that depart from the standard in [adr/](adr/README.md).

## Problem

Two pains, one on each side of the table:

- **Of whoever drives an electric car:** "Will I have enough charge when I leave tomorrow?" The person wants to know in seconds how much the car has, how much is left to fill up and where to charge on the way, without opening three apps.
- **Of whoever hires:** a résumé says "Swift 6, SwiftUI, modularization, tests, CI", but does not show it. Porsche Digital Barcelona asks for exactly this stack (Swift 6 with strict concurrency, SwiftUI, SPM, REST/BFF, GitHub Actions, XcodeGen, SwiftLint, Swift Testing, accessibility, localization) and the use of AI with agents. Rafael needs a repository that proves this in five minutes of reading.

## Audience

- **First:** whoever evaluates Rafael in the iOS Engineer interview (senior, hybrid) at Porsche Digital Barcelona: iOS engineers and leads who will open the repository, the README and the app on the simulator or on an iPhone.
- **Second, as the app's persona:** whoever has a Taycan or a Macan Electric and uses the phone to see battery, charge and trips.
- **Left out:** anyone who wants to control a real car. There is no connection to Porsche, account, login or real vehicle data; the app never goes to the App Store or public TestFlight.

## Positioning

"An unofficial EV companion concept, built in public with an AI-driven spec process."

- **The job's stack, for real in the code:** Swift 6 with strict concurrency (`Sendable`, `actor`, `@MainActor`) with no warnings, SwiftUI, one SPM target per feature, Swift Testing on all logic, XcodeGen and GitHub Actions green on every PR.
- **Accessible and in 10 languages:** VoiceOver, Dynamic Type up to the accessibility sizes and Reduce Motion checked on each screen; en, pt-BR, es, de, fr, it, ja, ko, zh-Hans and ru.
- **Visible process:** each phase has an analysis, REASONS Canvas, review and PR in the repository, and the README tells how the app was made with AI through SPDD.

## Name

It does not go to the store, so there is no App Store subtitle or name registration. "Taycan" and "Porsche" are trademarks of Porsche AG; the name only appears with "Concept" and the notice "Unofficial concept made for a job interview, not affiliated with Porsche" (ADR [0002](adr/0002-porsche-inspired-visual-without-porsche-assets.md)).

| Where | Text | Characters |
| --- | --- | --- |
| Name shown on the device | Taycan Companion Concept | 24 |
| Short line (README, GitHub) | Unofficial EV companion demo | 28 |
| Promise (About, README) | EV status, charging, trips | 26 |

## Competitors

| Alternative | What it does well | Where Taycan Companion Concept wins |
| --- | --- | --- |
| No app (car dashboard, looking at the plug) | Exact data, right away | Seeing from afar, before leaving, and knowing how much is left to fill up |
| My Porsche (official app) | Real car data, remote, chargers, routes | It does not compete: it is the experience reference. The concept shows its own reading and the open code behind it |
| Charging and route apps (ABRP, Chargemap, Electromaps) | Chargers and route planning | It integrates car state, charge and trip in one screen, with a charging Live Activity |
| Another portfolio repository | Shows code | Shows the whole process (canvas, reviews, PRs, CI) and the job's exact stack |

## Business and platforms

- **Business:** none. Free demo app, with no StoreKit, subscription, Pro or store (ADR [0004](adr/0004-trim-template-to-demo-scope.md)).
- **Distribution:** the code on GitHub (public repository only with Rafael's ok) and the app running on the simulator or on his iPhone.
- **Platforms:** iPhone and iPad in the demo's 1.0 (recommendation); Mac and Apple Vision Pro under decision in phase 1.
