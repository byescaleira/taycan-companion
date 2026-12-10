# 0010. Snapshot tests with swift-snapshot-testing on a pinned simulator

- **Status:** Accepted
- **Date:** 2026-11-30 (revised the same day: recording only in CI)
- **Change:** [`TCC-004`](../../spdd/prompt/TCC-004-202611301414-[Test]-quality-showcase.md)

## Context

Phase 4 closes 1.0 with snapshot tests of the screens, as the roadmap and the job ask.

A reference image is only valid when it is compared in the same environment in which it was recorded: same device model, same iOS version and same scale.
- CI runs on `macos-26`, with Xcode 26.6 and iOS 26.
- Rafael's machine has Xcode 27.2 and only the iOS 27.1 and 27.2 runtimes.
- iOS 26 and iOS 27 draw glass, fonts and bars differently, so a reference recorded on one breaks on the other.

The constitution asks for an ADR for every new external dependency.

## Decision

- **Library:** Point-Free's [`swift-snapshot-testing`](https://github.com/pointfreeco/swift-snapshot-testing), from 1.19, which already supports Swift Testing and attaches the diff to the result.
  - The version is pinned in `Package.resolved`.
  - It enters only the `TaycanCompanionSnapshotTests` test target, never the app or the other targets.
- **Reference device:** iPhone 17 Pro with the iOS 26 runtime that CI's Xcode brings (26.5 on 2026-11-30, with Xcode 26.6), at the device's 3x scale, with `precision` 0.99 and `perceptualPrecision` 0.98.
  - CI picks this device by name and version, not "the first iPhone".
  - **The references are recorded and compared only in CI.** Rafael's machine gets no new runtime or simulator: there the suite builds and skips (revision of 2026-11-30, at his request, because the extra simulator weighs on processing).
- **Outside the reference device, the suite is skipped**, with the reason in the result.
  - In CI, the `TEST_RUNNER_TAYCANCOMPANION_SNAPSHOTS=required` variable makes the suite fail instead of skipping, so CI never passes without comparing.
- **Glass drawn flat in the snapshots:** the capture of a package test (without a host app) does not draw Liquid Glass, and the glass buttons and surfaces come out black. The design system reads the `flatControls` environment value (default `false`), and only the snapshot scene turns it on: the primary button becomes a capsule in the primary token, and the surfaces, a solid background. The real glass is covered by the interface tests and by the showcase captures.
- **Local preview:** with `TEST_RUNNER_TAYCANCOMPANION_SNAPSHOTS=preview`, the suite draws the images on the already booted simulator (the iPhone Duo) in a temporary folder, without comparing, to check a screen before recording through CI.
- **Recording is always on purpose:** the CI `workflow_dispatch` with `record_snapshots: true` uploads the references as an artifact, and `scripts/snapshot.sh --download <run-id>` brings them to the repository. The commit that re-records says which screen changed.

## Consequences

- **Positive:**
  - every unintended visual change breaks the PR;
  - the diff shows up as an attachment in the `.xcresult`.
- **Negative:**
  - the repository gains 43 PNGs, about 9 MB;
  - the title and the bar buttons come out without the glass vibrancy on iOS 26.5, and the iPad stays out of the snapshots (covered by the real captures of the UI job);
  - each new reference needs a trip through CI, 10 to 15 minutes.
- **When the runner changes Xcode** (26.x to another, or to 27), the references are re-recorded in the commit that changes the reference device. This also holds for the "Xcode 27 on the runner" item in the backlog.

## Alternatives considered

- **`ImageRenderer` and own comparison, no dependency.** `ImageRenderer` does not draw `List`, `NavigationStack` and material like the real screen, and the diff, the tolerance and the recording would have to be written by hand.
- **iOS 26 runtime and reference simulator on Rafael's machine.** It was the first choice: iteration would be faster. It left in the revision of 2026-11-30, because the download and the extra simulator weigh on the machine, and Xcode 27 does not offer iOS 26.5 for download.
- **Local device (iOS 27) as reference and CI skipping the suite.** Discarded because CI would stop protecting the PR.
