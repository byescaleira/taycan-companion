import Foundation
import TaycanCompanionData
import TaycanCompanionDomain
import TaycanCompanionMock
import Testing

struct HTTPVehicleRepositoryTests {
    private let now = Date(timeIntervalSince1970: 1_795_870_000)

    private func make(
        _ scenario: NetworkScenario = .normal,
        latencies: NetworkScenario.Latencies = .instant, timeout: TimeInterval = 10
    ) -> (MockBFF, HTTPVehicleRepository, VehicleSnapshotCache) {
        let now = now
        let bff = MockBFF(scenario: scenario, latencies: latencies, now: { now })
        let folder = FileManager.default.temporaryDirectory
            .appending(path: "HTTPVehicleRepositoryTests-\(UUID().uuidString)")
        let cache = VehicleSnapshotCache(folder: folder)
        let configuration = bff.session().configuration
        configuration.timeoutIntervalForRequest = timeout
        let repository = HTTPVehicleRepository(
            baseURL: bff.baseURL, session: URLSession(configuration: configuration), cache: cache)
        return (bff, repository, cache)
    }

    @Test func mapsTheVehicleList() async throws {
        let vehicles = try await make().1.vehicles()
        #expect(vehicles.map(\.displayName) == ["Taycan 4S", "Macan 4 Electric"])
        #expect(vehicles.first?.spec.usableBatteryKWh == 97)
        #expect(vehicles.last?.spec.maxDCChargingKW == 270)
    }

    @Test func mapsTheTaycanStatus() async throws {
        let reading = try await make().1.status(for: VehicleID("taycan-4s"))
        let status = reading.status
        #expect(!reading.isFromCache)
        #expect(status.readAt == now)
        #expect(status.charge.percent == 78)
        #expect(status.estimatedRange.converted(to: .kilometers).value == 452)
        #expect(status.plug == .pluggedIn)
        #expect(status.lock == .locked)
        #expect(status.cabin.temperature.converted(to: .celsius).value == 21)
        #expect(status.odometer.converted(to: .kilometers).value == 12_480)
        #expect(status.tires[.frontLeft]?.value == 2.6)
    }

    @Test func keepsAMissingTireAsNil() async throws {
        let status = try await make().1.status(for: VehicleID("macan-4-electric")).status
        #expect(status.tires[.rearRight] == nil)
        #expect(status.charge.isLow)
    }

    @Test func serverErrorBecomesATypedError() async {
        await #expect(throws: TaycanCompanionError.server(statusCode: 500)) {
            try await make(.serverError).1.status(for: VehicleID("taycan-4s"))
        }
    }

    @Test func unknownVehicleIsNotFound() async {
        await #expect(throws: TaycanCompanionError.server(statusCode: 404)) {
            try await make().1.status(for: VehicleID("911"))
        }
    }

    @Test func offlineWithoutCacheThrowsOffline() async {
        await #expect(throws: TaycanCompanionError.offline) {
            try await make(.offline).1.status(for: VehicleID("taycan-4s"))
        }
    }

    @Test func offlineFallsBackToTheLastGoodReading() async throws {
        let (bff, repository, _) = make()
        let fresh = try await repository.status(for: VehicleID("taycan-4s"))
        bff.scenario = .offline
        let offline = try await repository.status(for: VehicleID("taycan-4s"))
        #expect(offline.isFromCache)
        #expect(offline.status == fresh.status)
    }

    @Test func offlineColdStartUsesTheCachedVehiclesAndReading() async throws {
        let (bff, repository, cache) = make()
        _ = try await repository.vehicles()
        let fresh = try await repository.status(for: VehicleID("taycan-4s"))
        bff.scenario = .offline
        let reopened = HTTPVehicleRepository(
            baseURL: bff.baseURL, session: bff.session(), cache: cache)
        let vehicles = try await reopened.vehicles()
        let reading = try await reopened.status(for: VehicleID("taycan-4s"))
        #expect(vehicles.map(\.displayName) == ["Taycan 4S", "Macan 4 Electric"])
        #expect(reading.isFromCache)
        #expect(reading.status == fresh.status)
    }

    @Test func offlineColdStartWithoutCacheThrowsOffline() async {
        await #expect(throws: TaycanCompanionError.offline) {
            try await make(.offline).1.vehicles()
        }
    }

    @Test func slowAnswerBeyondTheTimeoutThrowsTimeout() async {
        let latencies = NetworkScenario.Latencies(normal: .zero, slow: .seconds(5))
        await #expect(throws: TaycanCompanionError.timeout) {
            try await make(.slow, latencies: latencies, timeout: 0.2).1.status(
                for: VehicleID("taycan-4s"))
        }
    }

    @Test func invalidJSONIsADecodingError() async {
        await #expect(throws: TaycanCompanionError.decoding) {
            try await make().1.status(for: VehicleID("broken"))
        }
    }

    @Test func cancellationIsNotAnError() async {
        let latencies = NetworkScenario.Latencies(normal: .seconds(5), slow: .seconds(5))
        let repository = make(latencies: latencies).1
        let task = Task { try await repository.status(for: VehicleID("taycan-4s")) }
        task.cancel()
        await #expect(throws: CancellationError.self) { try await task.value }
    }
}
