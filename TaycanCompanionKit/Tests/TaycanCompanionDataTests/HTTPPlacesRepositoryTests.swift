import Foundation
import TaycanCompanionData
import TaycanCompanionDomain
import TaycanCompanionMock
import Testing

struct PlacesHarness {
    let bff: MockBFF
    let client: BFFClient
    let cache: VehicleSnapshotCache

    static let now = Date(timeIntervalSince1970: 1_796_032_800)

    init(
        _ scenario: NetworkScenario = .normal, latencies: NetworkScenario.Latencies = .instant,
        timeout: TimeInterval = 10, cache: VehicleSnapshotCache? = nil
    ) {
        let now = Self.now
        bff = MockBFF(scenario: scenario, latencies: latencies, now: { now })
        self.cache =
            cache
            ?? VehicleSnapshotCache(
                folder: FileManager.default.temporaryDirectory
                    .appending(path: "PlacesTests-\(UUID().uuidString)"))
        let configuration = bff.session().configuration
        configuration.timeoutIntervalForRequest = timeout
        client = BFFClient(baseURL: bff.baseURL, session: URLSession(configuration: configuration))
    }

    var trips: HTTPTripRepository { HTTPTripRepository(client: client, cache: cache) }
    var chargers: HTTPChargerRepository { HTTPChargerRepository(client: client, cache: cache) }
    var vehicles: HTTPVehicleRepository { HTTPVehicleRepository(client: client, cache: cache) }
}

struct HTTPTripRepositoryTests {
    @Test func readsTheTaycanTripsNewestFirst() async throws {
        let reading = try await PlacesHarness().trips.trips(for: VehicleID("taycan-4s"))
        #expect(!reading.isFromCache)
        #expect(reading.trips.count == 8)
        #expect(reading.trips.first?.origin == "Home")
        #expect(reading.trips.first?.destination == "Office")
        #expect(reading.trips.first?.energyKWh == 3.9)
        #expect(
            zip(reading.trips, reading.trips.dropFirst()).allSatisfy {
                $0.startedAt >= $1.startedAt
            })
        let summary = TripSummary.make(trips: reading.trips)
        #expect(((summary.averageKWhPer100Km ?? 0) * 10).rounded() / 10 == 20.6)
    }

    @Test func macanTripWithoutEnergyStaysWithoutIt() async throws {
        let reading = try await PlacesHarness().trips.trips(for: VehicleID("macan-4-electric"))
        let badalona = reading.trips.first { $0.destination == "Badalona" }
        #expect(badalona?.energyKWh == nil)
        #expect(badalona?.consumptionKWhPer100Km == nil)
    }

    @Test func offlineFallsBackToTheCache() async throws {
        let online = PlacesHarness()
        _ = try await online.trips.trips(for: VehicleID("taycan-4s"))
        let offline = PlacesHarness(.offline, cache: online.cache)
        let reading = try await offline.trips.trips(for: VehicleID("taycan-4s"))
        #expect(reading.isFromCache)
        #expect(reading.trips.count == 8)
    }

    @Test func offlineWithoutCacheThrows() async {
        await #expect(throws: TaycanCompanionError.offline) {
            try await PlacesHarness(.offline).trips.trips(for: VehicleID("taycan-4s"))
        }
    }

    @Test func serverErrorThrows() async {
        await #expect(throws: TaycanCompanionError.server(statusCode: 500)) {
            try await PlacesHarness(.serverError).trips.trips(for: VehicleID("taycan-4s"))
        }
    }

    @Test func slowReadBeyondTheTimeoutThrowsTimeout() async {
        let latencies = NetworkScenario.Latencies(normal: .zero, slow: .seconds(2))
        await #expect(throws: TaycanCompanionError.timeout) {
            try await PlacesHarness(.slow, latencies: latencies, timeout: 0.5).trips.trips(
                for: VehicleID("taycan-4s"))
        }
    }
}

struct HTTPChargerRepositoryTests {
    @Test func readsChargersAndDestinations() async throws {
        let map = try await PlacesHarness().chargers.chargerMap()
        #expect(!map.isFromCache)
        #expect(map.chargers.count == 13)
        #expect(map.destinations.count == 7)
        #expect(map.readAt == PlacesHarness.now)
        let glories = map.chargers.first { $0.id == ChargerID("glories-fast-hub") }
        #expect(glories?.kind == .fastDC)
        #expect(glories?.powerKW == 300)
        #expect(map.chargers.first { $0.id == ChargerID("badalona-retail-park") }?.freeSpots == nil)
        let madrid = map.destinations.first { $0.id == DestinationID("madrid") }
        #expect(
            madrid?.stops.map(\.chargerID.rawValue) == [
                "lleida-a2-fast", "zaragoza-a2-fast", "medinaceli-a2-fast",
            ])
    }

    @Test func offlineFallsBackToTheCache() async throws {
        let online = PlacesHarness()
        _ = try await online.chargers.chargerMap()
        let map = try await PlacesHarness(.offline, cache: online.cache).chargers.chargerMap()
        #expect(map.isFromCache)
        #expect(map.chargers.count == 13)
    }

    @Test func offlineWithoutCacheThrows() async {
        await #expect(throws: TaycanCompanionError.offline) {
            try await PlacesHarness(.offline).chargers.chargerMap()
        }
    }
}

struct VehicleStatusLocationTests {
    @Test func statusCarriesTheLocation() async throws {
        let reading = try await PlacesHarness().vehicles.status(for: VehicleID("taycan-4s"))
        #expect(reading.status.location?.name == "Home · Eixample")
        #expect(reading.status.location?.coordinate.latitude == 41.3917)
    }

    @Test func cacheWithoutLocationStillDecodes() async throws {
        let folder = FileManager.default.temporaryDirectory.appending(
            path: "LegacyCache-\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        let legacy = """
            {"cabin":{"climate_on":false,"temperature_celsius":21},"estimated_range_km":452,\
            "lock_state":"locked","odometer_km":12480,"plug_state":"plugged_in",\
            "read_at":"2026-11-28T09:42:00Z","state_of_charge_percent":78,\
            "tires_bar":{"front_left":2.6},"vehicle_id":"taycan-4s"}
            """
        try Data(legacy.utf8).write(to: folder.appending(path: "vehicle-taycan-4s.json"))
        let status = await VehicleSnapshotCache(folder: folder).status(for: VehicleID("taycan-4s"))
        #expect(status?.charge.percent == 78)
        #expect(status?.location == nil)
    }
}
