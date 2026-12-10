# 0003. GitHub Actions and XcodeGen in place of Xcode Cloud and the committed project

- **Status:** Accepted
- **Date:** 2026-11-28
- **Change:** [`TCC-001`](../../spdd/prompt/TCC-001-202611281410-[Feat]-foundation-vehicle-status.md)

## Context

Rafael's standard is Xcode Cloud with the scripts in `ci_scripts/`, no GitHub Actions, and the `.xcodeproj` committed with synchronized folders (constitution, rule 12; `sdd` skill, `defaults.md`, "CI", decision of 2026-10-22). The iOS Engineer job at Porsche Digital Barcelona asks for GitHub Actions, XcodeGen, Fastlane, SwiftLint and SwiftFormat, and Taycan Companion Concept exists to show that stack; at Rafael's request on 2026-11-28, this demo departs from the standard here. The app does not go to the App Store or TestFlight, so Xcode Cloud has no archive to make, and whoever evaluates the repository expects to see the checks on the GitHub PR itself.

## Decision

- **XcodeGen generates the project.** The `project.yml` at the root describes the app target (and, from phase 2, the Live Activity extension), the skill's build settings (`SWIFT_VERSION = 6.0`, `SWIFT_DEFAULT_ACTOR_ISOLATION = MainActor` in the app, `ENABLE_DEBUG_DYLIB = NO`, minimum version 26.0), the local `TaycanCompanionKit` package and the shared schemes. `TaycanCompanion/TaycanCompanion.xcodeproj` leaves git and goes into `.gitignore`; `TaycanCompanion.xcworkspace` stays committed and points to the generated project.
- **One pinned XcodeGen version,** installed by `scripts/install-xcodegen.sh` with version and checksum, on the same model as `scripts/install-swiftlint.sh`; `scripts/generate.sh` runs `xcodegen generate`, and `build.sh`, `test.sh` and `verify.sh` call `generate.sh` before `xcodebuild`.
- **GitHub Actions is the CI.** A `.github/workflows/ci.yml` workflow, on pull request to `development` and `main` and on push to `development`, on a `macos` runner hosted by GitHub, runs: `scripts/lint.sh` (formatting and strict SwiftLint), `scripts/generate.sh`, `scripts/build.sh Debug` for the 1.0 platforms with `CODE_SIGNING_ALLOWED=NO`, the whole `scripts/test.sh` on the simulator and `scripts/audit.sh`. The `xcodebuild` results go as a job artifact. No secrets, no signing, no archive, no deploy.
- **`ci_scripts/` leaves the repository.** Xcode Cloud is not used in this demo.
- **Formatting stays on Xcode's `swift-format`** (`scripts/format.sh`), which fills the role of the SwiftFormat the job asks for without a new dependency; the README says this in full. Fastlane is left for the phase 4 analysis.

## Consequences

- Each phase's PR shows the green GitHub checks, which is exactly what the job asks to see; CI of a public repository on a hosted runner does not consume paid minutes.
- The `.pbxproj` disappears from the diff, project conflicts end and `project.yml` becomes the source of the project; whoever clones runs `scripts/generate.sh` before opening the workspace (a step in the README).
- It becomes an obligation: keep `project.yml` in sync with the package, pin the Xcode version in the workflow (`xcode-select` to the version installed on the runner) and check that the runner has the SDK the code uses; everything from system 27 stays behind `#available`.
- Xcode Cloud's interface and StoreKit tests do not exist here; the interface ones enter in phase 4, in the same workflow.
- The constitution, rules 7 and 12, changes in the same commit that accepts this ADR; `AGENTS.md` (the CI line and the command table) and `README.md` change along with it.

## Alternatives considered

- **Xcode Cloud (standard):** it does not show GitHub Actions or XcodeGen, which are the reason for the demo, and it needs the app registered in App Store Connect.
- **Keep the `.xcodeproj` committed and use XcodeGen only in CI:** two sources of truth for the project, which diverge at the first new file.
- **Tuist:** it generates the project and handles dependencies, but the job cites XcodeGen, and Tuist brings more surface than a demo needs.
- **SwiftFormat (nicklockwood) in place of `swift-format`:** a new dependency just to swap a tool that already comes with Xcode and that the template's lint already uses.
