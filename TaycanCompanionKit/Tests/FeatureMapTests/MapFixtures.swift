import FeatureMap
import Foundation
import TaycanCompanionDomain

enum MapFixtures {
    static let taycanID = VehicleID("taycan-4s")
    static let macanID = VehicleID("macan-4-electric")
    static let metric = Locale(identifier: "en_US@measure=metric")
    static let home = Coordinate(latitude: 41.3917, longitude: 2.1649)

    static let calendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "America/New_York") ?? .gmt
        return calendar
    }()

    static let now =
        calendar.date(
            from: DateComponents(year: 2026, month: 11, day: 30, hour: 10, minute: 0))
        ?? .distantPast
    static let earlier =
        calendar.date(
            from: DateComponents(year: 2026, month: 11, day: 30, hour: 9, minute: 42))
        ?? .distantPast

    static let vehicles = [
        Vehicle(
            id: taycanID, displayName: "Taycan 4S", modelLine: "Taycan", modelYear: 2025,
            spec: VehicleSpec(
                grossBatteryKWh: 105, usableBatteryKWh: 97, maxDCChargingKW: 320,
                maxACChargingKW: 11)),
        Vehicle(
            id: macanID, displayName: "Macan 4 Electric", modelLine: "Macan", modelYear: 2025,
            spec: VehicleSpec(
                grossBatteryKWh: 100, usableBatteryKWh: 95, maxDCChargingKW: 270,
                maxACChargingKW: 11)),
    ]

    static func charger(
        _ id: String, _ name: String, _ position: (Double, Double), kind: PublicChargerKind,
        power: Double, spots: (free: Int?, total: Int), readAt: Date = now
    ) -> PublicCharger {
        PublicCharger(
            id: ChargerID(id), name: name,
            coordinate: Coordinate(latitude: position.0, longitude: position.1), kind: kind,
            powerKW: power, connectors: [kind == .fastDC ? "CCS2" : "Type 2"],
            freeSpots: spots.free, totalSpots: spots.total, readAt: readAt)
    }

    static func chargers(readAt: Date = now) -> [PublicCharger] {
        [
            charger(
                "glories", "Glòries Fast Hub", (41.4036, 2.1874), kind: .fastDC, power: 300,
                spots: (4, 6),
                readAt: readAt),
            charger(
                "diagonal", "Diagonal Mar Fast", (41.4108, 2.2163), kind: .fastDC, power: 150,
                spots: (2, 4), readAt: readAt),
            charger(
                "sants", "Sants Station", (41.3791, 2.1402), kind: .ac, power: 22, spots: (3, 8),
                readAt: readAt),
            charger(
                "portvell", "Port Vell Parking", (41.3770, 2.1830), kind: .ac, power: 22,
                spots: (0, 6),
                readAt: readAt),
            charger(
                "badalona", "Badalona Retail Park", (41.4410, 2.2390), kind: .ac, power: 11,
                spots: (nil, 4), readAt: readAt),
            charger(
                "zaragoza", "Zaragoza A-2 Fast", (41.6560, -0.8770), kind: .fastDC, power: 300,
                spots: (2, 4), readAt: readAt),
            charger(
                "lleida", "Lleida A-2 Fast", (41.6040, 0.6100), kind: .fastDC, power: 350,
                spots: (4, 6),
                readAt: readAt),
            charger(
                "medinaceli", "Medinaceli A-2 Fast", (41.1700, -2.4330), kind: .fastDC, power: 150,
                spots: (1, 2), readAt: readAt),
            charger(
                "macanet", "Maçanet AP-7 Fast", (41.7740, 2.7480), kind: .fastDC, power: 150,
                spots: (2, 2),
                readAt: readAt),
        ]
    }

    static func km(_ value: Double) -> Measurement<UnitLength> {
        Measurement(value: value, unit: .kilometers)
    }

    static func destination(
        _ id: String, _ name: String, _ kilometers: Double, stops: [(String, Double)] = []
    )
        -> Destination
    {
        Destination(
            id: DestinationID(id), name: name, coordinate: home, roadDistance: km(kilometers),
            stops: stops.map {
                RouteCharger(chargerID: ChargerID($0.0), distanceFromStart: km($0.1))
            })
    }

    static let madridStops = [("lleida", 165.0), ("zaragoza", 305.0), ("medinaceli", 460.0)]

    static let destinations = [
        destination("lisbon", "Lisbon", 1250, stops: madridStops),
        destination("sitges", "Sitges", 42),
        destination("montserrat", "Montserrat", 62),
        destination("girona", "Girona", 102, stops: [("macanet", 70)]),
        destination("andorra", "Andorra la Vella", 200),
        destination("valencia", "Valencia", 350),
        destination("madrid", "Madrid", 620, stops: madridStops),
    ]

    static func map(isFromCache: Bool = false, readAt: Date = now, chargers: [PublicCharger]? = nil)
        -> ChargerMap
    {
        ChargerMap(
            chargers: chargers ?? self.chargers(readAt: readAt), destinations: destinations,
            readAt: readAt, isFromCache: isFromCache)
    }

    static func status(
        _ id: VehicleID, percent: Int, range: Double, isFromCache: Bool = false, readAt: Date = now
    ) -> VehicleReading {
        VehicleReading(
            status: VehicleStatus(
                vehicleID: id, readAt: readAt, charge: StateOfCharge(percent: percent),
                estimatedRange: km(range), plug: .pluggedIn, lock: .locked,
                cabin: CabinState(
                    temperature: Measurement(value: 21, unit: .celsius), isClimateOn: false),
                odometer: km(12480),
                tires: TirePressures(
                    frontLeft: nil, frontRight: nil, rearLeft: nil, rearRight: nil),
                location: VehicleLocation(coordinate: home, name: "Home · Eixample")),
            isFromCache: isFromCache)
    }
}

actor StubChargerRepository: ChargerRepository {
    var result: Result<ChargerMap, TaycanCompanionError>

    init(_ result: Result<ChargerMap, TaycanCompanionError> = .success(MapFixtures.map())) {
        self.result = result
    }

    func set(_ result: Result<ChargerMap, TaycanCompanionError>) { self.result = result }

    func chargerMap() async throws -> ChargerMap { try result.get() }
}

actor StubMapGarage: VehicleRepository {
    var statuses: [VehicleID: Result<VehicleReading, TaycanCompanionError>] = [
        MapFixtures.taycanID: .success(
            MapFixtures.status(MapFixtures.taycanID, percent: 78, range: 452)),
        MapFixtures.macanID: .success(
            MapFixtures.status(MapFixtures.macanID, percent: 18, range: 98)),
    ]

    func set(_ result: Result<VehicleReading, TaycanCompanionError>, for id: VehicleID) {
        statuses[id] = result
    }

    func vehicles() async throws -> [Vehicle] { MapFixtures.vehicles }

    func status(for id: VehicleID) async throws -> VehicleReading {
        guard let result = statuses[id] else { throw TaycanCompanionError.unexpected }
        return try result.get()
    }
}

@MainActor
func makeMapModel(
    _ repository: StubChargerRepository = StubChargerRepository(),
    garage: StubMapGarage = StubMapGarage(), saved: VehicleID? = nil,
    locale: Locale = MapFixtures.metric
) -> MapModel {
    MapModel(
        repository: repository, garage: garage, savedSelection: saved, remember: { _ in },
        now: { MapFixtures.now }, calendar: MapFixtures.calendar, locale: { locale })
}

func spaced(_ text: String?) -> String? {
    text?.replacingOccurrences(of: "\u{202F}", with: " ")
}
