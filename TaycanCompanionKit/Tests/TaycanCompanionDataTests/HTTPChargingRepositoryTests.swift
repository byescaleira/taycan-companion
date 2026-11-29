import Foundation
import TaycanCompanionData
import TaycanCompanionDomain
import TaycanCompanionMock
import Testing

struct HTTPChargingRepositoryTests {
    private let taycan = VehicleID("taycan-4s")
    private let macan = VehicleID("macan-4-electric")
    private let now = Date(timeIntervalSince1970: 1_795_946_400)

    private func make(
        _ scenario: NetworkScenario = .normal, latencies: NetworkScenario.Latencies = .instant,
        timeout: TimeInterval = 10, cache: VehicleSnapshotCache? = nil
    ) -> (MockBFF, HTTPChargingRepository, VehicleSnapshotCache) {
        let now = now
        let bff = MockBFF(scenario: scenario, latencies: latencies, now: { now })
        let cache =
            cache
            ?? VehicleSnapshotCache(
                folder: FileManager.default.temporaryDirectory
                    .appending(path: "HTTPChargingRepositoryTests-\(UUID().uuidString)"))
        let configuration = bff.session().configuration
        configuration.timeoutIntervalForRequest = timeout
        let client = BFFClient(
            baseURL: bff.baseURL, session: URLSession(configuration: configuration))
        return (bff, HTTPChargingRepository(client: client, cache: cache), cache)
    }

    @Test func readsTheTaycanAtHome() async throws {
        let reading = try await make().1.charging(for: taycan)
        #expect(!reading.isFromCache)
        #expect(reading.session.phase == .idle)
        #expect(reading.session.charge.percent == 78)
        #expect(reading.session.charger == .homeAC)
        #expect(reading.settings.limit == .default)
        #expect(reading.session.readAt == now)
    }

    @Test func startReturnsTheChargingSession() async throws {
        let reading = try await make().1.start(taycan)
        #expect(reading.session.phase == .charging)
        #expect(reading.session.powerKW == 11)
        let endsAt = try #require(reading.session.endsAt)
        #expect((endsAt.timeIntervalSince(now) / 60).rounded(.up) == 11)
    }

    @Test func stopReturnsTheIdleSession() async throws {
        let (_, repository, _) = make()
        _ = try await repository.start(taycan)
        let reading = try await repository.stop(taycan)
        #expect(reading.session.phase == .idle)
    }

    @Test func savesTheLimitAndTheDeparture() async throws {
        let settings = ChargingSettings(
            limit: ChargeLimit(percent: 90),
            departure: DepartureSchedule(hour: 7, minute: 30, isEnabled: true))
        let reading = try await make().1.save(settings, for: taycan)
        #expect(reading.settings.limit.percent == 90)
        #expect(reading.settings.departure == settings.departure)
    }

    @Test func removingTheDepartureClearsIt() async throws {
        let (_, repository, _) = make()
        _ = try await repository.save(
            ChargingSettings(departure: DepartureSchedule(hour: 7, minute: 30, isEnabled: true)),
            for: taycan)
        let reading = try await repository.save(ChargingSettings(), for: taycan)
        #expect(reading.settings.departure == nil)
    }

    @Test func unpluggedStartThrowsNotPluggedIn() async {
        await #expect(throws: TaycanCompanionError.notPluggedIn) {
            try await make().1.start(macan)
        }
    }

    @Test func offlineReadFallsBackToTheCache() async throws {
        let (_, repository, cache) = make()
        _ = try await repository.charging(for: taycan)
        let reading = try await make(.offline, cache: cache).1.charging(for: taycan)
        #expect(reading.isFromCache)
        #expect(reading.session.charge.percent == 78)
    }

    @Test func offlineReadWithoutCacheThrowsOffline() async {
        await #expect(throws: TaycanCompanionError.offline) {
            try await make(.offline).1.charging(for: taycan)
        }
    }

    @Test func offlineCommandNeverUsesTheCache() async throws {
        let (_, repository, cache) = make()
        _ = try await repository.charging(for: taycan)
        await #expect(throws: TaycanCompanionError.offline) {
            try await make(.offline, cache: cache).1.start(taycan)
        }
    }

    @Test func serverErrorOnACommandKeepsTheStatusCode() async {
        await #expect(throws: TaycanCompanionError.server(statusCode: 500)) {
            try await make(.serverError).1.stop(taycan)
        }
    }

    @Test func slowCommandBeyondTheTimeoutThrowsTimeout() async {
        let latencies = NetworkScenario.Latencies(normal: .zero, slow: .seconds(2))
        await #expect(throws: TaycanCompanionError.timeout) {
            try await make(.slow, latencies: latencies, timeout: 0.5).1.start(taycan)
        }
    }

    @Test func statusCarriesTheChargingEnd() async throws {
        let now = now
        let bff = MockBFF(latencies: .instant, now: { now })
        let folder = FileManager.default.temporaryDirectory.appending(path: UUID().uuidString)
        let cache = VehicleSnapshotCache(folder: folder)
        let client = BFFClient(baseURL: bff.baseURL, session: bff.session())
        _ = try await HTTPChargingRepository(client: client, cache: cache).start(taycan)
        let status = try await HTTPVehicleRepository(client: client, cache: cache).status(
            for: taycan)
        #expect(status.status.plug == .charging)
        #expect(status.status.chargingEndsAt != nil)
    }
}
