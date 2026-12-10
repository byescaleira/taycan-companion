# 0007. A `nonisolated(unsafe)` capture in `MockBFFProtocol`

- **Status:** Accepted
- **Date:** 2026-11-28
- **Change:** [`TCC-001`](../../spdd/prompt/TCC-001-202611281410-[Feat]-foundation-vehicle-status.md)

## Context

The simulated BFF (ADR [0005](0005-simulated-bff-for-vehicle-data.md)) is a subclass of `URLProtocol`. In the iOS 27 SDK, `URLProtocolClient` is `Sendable`, but `URLProtocol` is not. To answer after the simulated latency, `startLoading()` creates a `Task` that has to pass its own instance to the `client`. Swift 6 refuses that capture ("passing closure as a 'sending' parameter risks causing data races"), and declaring the subclass `@unchecked Sendable` does not solve it: region analysis still treats `self` as non-`Sendable`. The norms of the `TCC-001` canvas forbid `nonisolated(unsafe)` and `@unchecked Sendable` without an ADR.

## Decision

- Use a single `nonisolated(unsafe) let owner = self` capture in `MockBFFProtocol.startLoading()`, and no other concurrency exception in the app.
- The `Task` only passes the response to the `client` (which is `Sendable`) and checks for cancellation before answering; the network scenario and the registry of the BFF instances stay in verified `Sendable` types, with `Mutex`.
- The class is not marked `Sendable` in any way.

## Consequences

- The simulated BFF answers with real latency and cancellation, without blocking the loading system's queue.
- The `code-reviewer` checks that no other `nonisolated(unsafe)`, `@unchecked Sendable` or `@preconcurrency` entered the diff, besides the `@unchecked Sendable` that already existed in the template's `LanguageSetting`.
- If Foundation marks `URLProtocol` as `Sendable`, the capture becomes an ordinary capture of `self`.

## Alternatives considered

- **`@unchecked Sendable` on the subclass:** it was the first attempt; the compiler still refuses the capture.
- **Block `startLoading()` with `Thread.sleep`:** no exception, but it freezes the system's queue and ignores cancellation.
- **Replace `URLProtocol` with an own `HTTPClient` protocol:** it would change ADR 0005 and hide `URLSession`, which is what the demo wants to show.
