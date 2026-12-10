# 0005. Car data through a simulated REST API inside the app

- **Status:** Accepted
- **Date:** 2026-11-28
- **Change:** [`TCC-001`](../../spdd/prompt/TCC-001-202611281410-[Feat]-foundation-vehicle-status.md)

## Context

Taycan Companion Concept has no access to a car or to Porsche's API, and cannot have: there is no contract, account or key. At the same time, the job asks for REST and BFF networking, `async`/`await`, strict concurrency and tests, and an app that reads data from an in-memory constant shows none of that. Whoever evaluates also needs to see the error, slowness and no-network states without turning off the Mac's Wi-Fi.

## Decision

- **The domain defines the contract.** `TaycanCompanionDomain` declares the car entities as `struct` `Sendable`s and the `VehicleRepository` protocol (`vehicles()` and `status(for:)`, `async throws`), without knowing about HTTP.
- **`TaycanCompanionData` speaks real HTTP.** An `HTTPVehicleRepository` uses `URLSession` with `async`/`await` against a versioned REST BFF (`GET /api/v1/vehicles`, `GET /api/v1/vehicles/{id}/status`), decodes `Codable` DTOs and maps them to the domain; transport, HTTP status and decoding errors become cases of `TaycanCompanionError`. The last good status of each car stays in a cache `actor` that writes JSON to the app's Application Support.
- **The BFF runs inside the app.** A new `TaycanCompanionMock` target brings a `URLProtocol` that answers these routes with packaged JSON fixtures (Taycan 4S and Macan 4 Electric), simulated latency and injectable failures (`normal`, `slow`, `offline`, `serverError`). The app registers this protocol in the `URLSessionConfiguration` it hands to the repository; no request leaves the device. Switching to a real BFF would be just another `baseURL` and another configuration.
- **The network modes stay in view.** Settings gets a "Demo" section with the simulated network mode, to show the loading, error and offline states in the interview.
- **The example numbers are illustrative.** The fixtures use values close to those published by Porsche (battery capacity, charging power, WLTP consumption), checked in the phase and marked as an example in the README; the app never says they are official data.

## Consequences

- The network code, the mapping, the cache and the errors are tested with Swift Testing against the same `URLProtocol`, without a server, deterministically.
- Whoever runs the app sees real latency and failures through the same path as production code.
- `TaycanCompanionMock` is a dependency of the app (not only of the tests), and so it enters the `TaycanCompanionKit` product; `docs/architecture.md` gets its line.
- No personal data and no outbound network: `PrivacyInfo.xcprivacy` declares only the required-reason APIs used (`UserDefaults`, file date).

## Alternatives considered

- **Fixed in-memory data in the domain:** it does not show networking, `Codable`, cache or errors.
- **Local Node or Vapor server:** it would show a real BFF, but it needs a process running next to the app and does not work on the iPhone outside the Mac's network.
- **Third-party public API for the car:** there is no public car API without the owner's account; public chargers are another subject (phase 3).
