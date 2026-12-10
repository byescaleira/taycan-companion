# Validation

How to verify Taycan Companion Concept, from the automatic to what depends on the simulator and the iPhone. The app does not go to the App Store or TestFlight ([ADR 0004](adr/0004-trim-template-to-demo-scope.md)); validation serves the demo and each phase's PRs. The evidence of each phase stays in `docs/evidence/<ID>/`.

## Automatic

Run before each commit; GitHub Actions repeats the same steps on each PR ([ADR 0003](adr/0003-github-actions-and-xcodegen-instead-of-xcode-cloud.md)).

```sh
scripts/format.sh
scripts/lint.sh
scripts/generate.sh
scripts/build.sh Debug ios
scripts/test.sh
scripts/audit.sh
```

- Zero compiler warnings in the app and in the package tests, in the Mac's Xcode and in the GitHub runner's.
- `scripts/test.sh` uses the simulator only through the sim-monitor (`scripts/simulator.sh acquire`, `TAYCANCOMPANION_TEST_DESTINATION="platform=iOS Simulator,id=<udid>"`, `release`).
- `TaycanCompanionSnapshotTests` compares the screens with the references in `__Snapshots__/` only on CI's reference device, the iPhone 17 Pro with iOS 26.5 ([ADR 0010](adr/0010-snapshot-tests-on-a-pinned-simulator.md)). Outside it, the suite builds and skips. To re-record, run the "CI" workflow by hand with `record_snapshots` and bring the images with `scripts/snapshot.sh --download <run-id>`.
- `scripts/ui-test.sh` runs the interface flows and the accessibility audit (`performAccessibilityAudit`, with the exceptions named in `AccessibilityAuditTests`). Locally, use only the iPhone Duo already installed: that is where the accessibility audit is the phase gate. In CI, the "UI tests (iOS)" job runs the flows on the iPhone 17 Pro, without the audit (the runner's iOS 26.5 gives a contrast false positive), and generates the showcase captures on the 13" iPad Pro, brought with `scripts/screenshots.sh <run-id>`.
- Never create a simulator or download a runtime on Rafael's machine: what needs another device runs in CI.
- `scripts/audit.sh` only runs when the package has the `TaycanCompanionAudit` target.

## Manual script for the phase

Check it on the phase's build and record the result in `docs/evidence/<ID>/qa.md`.

### Devices

- [ ] iPhone and iPad simulator through the sim-monitor.
- [ ] Rafael's physical iPhone, when it is available.

### Vehicle

- [ ] Taycan 4S and Macan 4 Electric: hero, chips, details and tires with the sample values.
- [ ] Switch cars through the title menu; the chosen car comes back after closing and opening the app.
- [ ] Settings › Demo › Network on "Slow", "Offline" and "Server error": placeholder, offline with the cache, error on the screen with "Try Again", and the footer "Couldn't refresh. Showing the last reading." when there was a reading.
- [ ] en-US locale (mi, °F, psi) and de-DE (km, °C, bar).

### Charging

- [ ] Taycan at home: "Start charging", the charge moving, "Full in … · …", power and energy; "Stop charging" goes back to "Plugged in".
- [ ] Macan with "Unplugged": "Plug in to charge"; with "Fast charger": "Charges to 80% in 18 min".
- [ ] "Schedule" sheet: departure time, limit, "Starts at … · Ready by …", the notice "Can't reach …", save and "Remove schedule".
- [ ] Settings › Demo › "Speed" on "Fast": a whole charge in minutes.
- [ ] Live Activity on the lock screen and in the Dynamic Island (compact, minimal, expanded), "Stop" through the activity, activity dimmed without an update and ended at the end.
- [ ] Live Activities turned off in the system Settings: the charge starts and the tab shows the notice.

### Trips and Map

- [ ] Trips: "20.6 kWh/100 km", "448 km · 8 trips", the chart and the trips; the detail in the stack on the iPhone and beside it on the iPad and the open foldable.
- [ ] Map: the car and the chargers on the map; "List" switches to the list and "Map" goes back; the "Fast (DC)" filter changes both.
- [ ] Charger sheet: "80% in … here", "Open in Maps" opens Apple Maps.
- [ ] "Can I make it?": Valencia "Reachable", Montserrat with the Macan "Tight", Madrid with the stop in Zaragoza.
- [ ] Settings › Demo › Network on "Offline": the Map opens on the list with the notice.
- [ ] Vehicle: "Can I make it?" opens the Map on the sheet; Charging disconnected: "Find a charger".

### Interface

- [ ] iPhone portrait and landscape, foldable iPhone open and closed, iPad in Split View and Slide Over.
- [ ] Light and dark theme and the 10 languages (long texts in German and Russian, without clipping).

### Accessibility

- [ ] VoiceOver: the hero is a single element ("Taycan 4S. Battery, 78 percent. Estimated range, …"); chips read by their text; the reading order makes sense.
- [ ] VoiceOver on Charging: "Taycan 4S. Charging, 78 percent. Limit 80 percent. Full in …, at …." and the charge button apart.
- [ ] Dynamic Type up to AX5, with no clipped or overlapping text.
- [ ] Reduce Motion: the charge bar appears already at the value; the Lottie animations stay on the poster.
- [ ] Increased contrast and Differentiate Without Color: the state does not depend on color alone (chips with symbol and text).

### Brand and license

- [ ] `git ls-files | grep -i -E '\.(otf|ttf|woff2?)$|porsche.*\.(svg|png|pdf)$'` lists no font, icon or crest file.
- [ ] About and the README carry "Unofficial concept made for a job interview, not affiliated with Porsche."
