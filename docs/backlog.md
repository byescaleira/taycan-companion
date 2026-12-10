# Backlog

What is missing, by priority. Completed items leave here; the reason for the decisions stays in [adr/](adr/README.md) and the phases in [roadmap.md](roadmap.md).

## Product

- **[P2] Catalan.** An 11th language for Barcelona, outside the standard of 10 (`defaults.md`); needs an ADR.
- **[P3] Mac and visionOS.** Outside the demo's 1.0 (ADR 0006).

- **[P2] End-of-charge notice.** A local notification when the charge reaches the limit, with the permission request (outside phase 2).
- **[P3] Live Activity push.** APNs with a small server, if Rafael asks after 1.0 (ADR 0008).
- **[P2] Planner with several stops.** "Can I make it?" plans one stop only; trips like Lisbon say "Needs more than one stop" (outside phase 3).
- **[P3] Real chargers and location.** A public chargers API and Core Location "when in use" were left out by ADR 0009; they come back only with a new ADR.
- **[P3] Energy price and charger reservation.** Outside phase 3, with no data source.

## Code quality

- **[P3] Snapshots of the Live Activity and the map.** The extension is not in the package and MapKit is not deterministic; both stay with the captures and the interface tests (`TCC-004`).

- **[P2] Xcode 27 on the GitHub runner.** When `macos-26` brings Xcode 27:
  - remove the `#if compiler(>=6.4)` from `GuideSheet` and check that CI builds with SDK 27;
  - return `AccessibilityAuditTests` to the UI job (today iOS 26.5 gives a contrast false positive);
  - re-record the snapshots on the new reference device (ADR 0010).
- **[P3] `YearMonth` and `TaycanCompanionCalendar`.** Left over from the template with no use in the app; to go when a phase touches the domain.

## Pending visual verification

- **[P1] Physical iPhone.** The phases were seen on the simulator (iPhone Duo); installing on Rafael's iPhone is missing. The title menu, which did not show in the large title, became an inline title in phase 4.
- **[P2] Scripts that only the device shows.** VoiceOver heard, Reduce Motion, the iPhone Duo open and half open, the iPad landscape and "Open in Maps" were left without executed proof in phase 4 (`docs/evidence/TCC-004/qa.md`).
