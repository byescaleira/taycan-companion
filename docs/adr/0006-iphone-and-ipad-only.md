# 0006. iPhone and iPad in the demo's 1.0

- **Status:** Accepted
- **Date:** 2026-11-28
- **Change:** [`TCC-001`](../../spdd/prompt/TCC-001-202611281410-[Feat]-foundation-vehicle-status.md)

## Context

The standard for Rafael's apps is a single codebase for iPhone, iPad, Mac and Apple Vision Pro, with a build of the three platforms before each merge (constitution, rules 5 and 7; `sdd` skill, `defaults.md`, "Platforms"). The job is for an iOS Engineer; the charging Live Activity (phase 2) and the chargers' MapKit (phase 3) belong to the iPhone; and each extra platform costs CI minutes and a round of visual verification. By Rafael's decision on 2026-11-28, at the phase 1 analysis stop, the demo's 1.0 stays on iPhone and iPad.

## Decision

- **Build and verify only iOS and iPadOS:** `SUPPORTED_PLATFORMS = iphoneos iphonesimulator`, `TARGETED_DEVICE_FAMILY = 1,2` in `project.yml`, `platforms: [.iOS("26.0")]` in `Package.swift`, and `scripts/build.sh` and CI with only `ios`.
- **The layout stays adaptive within iOS:** iPhone in portrait and landscape, iPad in all orientations, Split View and Slide Over, and the foldable iPhone open, closed and half open, as rule 5 requires.
- **The template's `#if os(macOS)` and `#if os(visionOS)` leave** when the phase touches the file; no new code is written for those platforms.
- Mac and visionOS come back by a new ADR, if Rafael asks after 1.0.

## Consequences

- Shorter build and CI (one platform), visual verification focused on iPhone and iPad.
- The constitution, rules 5 and 7 ("3 platforms"), changes in the same commit that accepts this ADR; `AGENTS.md`, `scripts/verify.sh` and `scripts/build.sh` change along with it.
- The app loses the Mac and visionOS showcase, which the job does not ask for.

## Alternatives considered

- **The four template platforms:** it shows reach, but doubles the cost of CI and verification in an iOS demo, and the Live Activity and the map would have platform alternatives to write.
- **iPhone only:** simpler still, but the iPad costs little with the template's adaptive layout and shows the layout rule in action.
