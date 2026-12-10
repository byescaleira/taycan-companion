# 0009. Sample trips, chargers and destinations in the simulated BFF, with MapKit only for the map

- **Status:** Accepted
- **Date:** 2026-11-30
- **Change:** [`TCC-003`](../../spdd/prompt/TCC-003-202611301137-[Feat]-trips-chargers.md)

## Context

Phase 3 shows:
- the recent trips with consumption;
- the chargers near the car on a map;
- whether the car reaches a destination with the current charge.

The roadmap left the choice between sample data and a public chargers API to the analysis.

Rule 14 of the constitution says nothing leaves the device. The MapKit map, however, downloads Apple's tiles. The rule becomes imprecise as soon as there is a map in the app.

In the `TCC-003` analysis, Rafael chose:
- the sample data in the simulated BFF;
- the map centered on the car, without Core Location.

## Decision

- **Trips, chargers and destinations are fixtures of the simulated BFF** (ADR [0005](0005-simulated-bff-for-vehicle-data.md)):
  - served by `GET /api/v1/vehicles/{id}/trips`, `GET /api/v1/chargers` and `GET /api/v1/destinations`;
  - sample names and positions in the Barcelona region and on the roads to Valencia and Madrid;
  - no real operator;
  - the trip dates are relative to the reading time.
- **The car has a position:** `GET /api/v1/vehicles/{id}/status` gets the optional `location` field, and the map centers on it.
- **The range follows the charge:** the BFF recalculates `estimated_range_km` from the simulated charge, in proportion to the fixture.
- **No Core Location:**
  - no location permission request;
  - no `NSLocation*` key in `Info.plist`.
- **MapKit only draws the base map.**
  - No app data goes with it: not the car's position, not the destination, not a search.
  - It does not use `MKLocalSearch` or `MKDirections`.
  - "Open in Maps" only opens Apple Maps with the coordinate of a sample charger, by a gesture from the person.
- **Rule 14 of the constitution now says:** "no app data leaves the device; the base map comes from Apple through MapKit, with no app data".

## Consequences

- **Tests:** they are deterministic, including the range to the destination and the suggested stop.
- **Offline:** the demo works without a network, with the map replaced by the list.
- **What is not real:**
  - the chargers, the spots and the road distances are samples;
  - the list, the sheet and the result say so in the footer.
- **Privacy:** `PrivacyInfo.xcprivacy` stays with no data collected.
- **Network:** MapKit makes requests to Apple through the system itself.

## Alternatives considered

- **[Open Charge Map](https://openchargemap.org/site/develop/api):**
  - real data;
  - it needs a key and sends the queried region to a third party;
  - it has an attribution license (CC BY 4.0);
  - the tests stop being deterministic.
- **Core Location "when in use":** it shows the chargers near the phone, but collects data from the person. In a car companion, the reference is the car.
- **`MKLocalSearch` and `MKDirections`:** they give the real address and route, but send the text and the route to Apple, depend on the network and change with traffic.
