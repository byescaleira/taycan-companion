# 0011. No Fastlane in the demo

- **Status:** Accepted
- **Date:** 2026-11-30
- **Change:** [`TCC-004`](../../spdd/prompt/TCC-004-202611301414-[Test]-quality-showcase.md)

## Context

The roadmap left Fastlane for the phase 4 analysis to decide, because the job cites it.

- Fastlane's strengths are signing (`match`), packaging (`gym`) and sending to the store (`pilot`, `deliver`).
- The app never goes to the App Store or TestFlight (constitution, rule 9), so none of that has a use here.
- Build, tests, lint, audit and captures already come from the scripts in `scripts/` and from GitHub Actions.

In the `TCC-004` analysis, Rafael chose not to adopt Fastlane and to write down why.

## Decision

- **No `Gemfile`, `Fastfile` or Ruby dependency** in the repository.
- The showcase captures come from the interface test (`ShowcaseCaptureTests`) and from `scripts/screenshots.sh`.
- The README explains the choice in one sentence and says when Fastlane would come in: the day there is signing and distribution, with `match` and `pilot` in a GitHub Actions job.

## Consequences

- **Positive:**
  - a single path for build, test and capture;
  - no Ruby version to maintain in CI.
- **Negative:** whoever looks for a `Fastfile` in the repository does not find it. The README answers that.

## Alternatives considered

- **Fastlane only for the captures** (`fastlane snapshot`). It would give the captures in several languages, but it would create a second capture path next to the interface test.
- **Fastlane for everything** (`scan`, `snapshot`, `gym`). `scan` would repeat `scripts/test.sh`, and `gym` would have nowhere to send to.
