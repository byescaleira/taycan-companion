import FeatureTrips
import Foundation
import TaycanCompanionDomain

enum TripsFixtures {
    static let taycanID = VehicleID("taycan-4s")
    static let macanID = VehicleID("macan-4-electric")
    static let metric = Locale(identifier: "en_US@measure=metric")

    static let calendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "America/New_York") ?? .gmt
        return calendar
    }()

    static func date(_ day: Int, _ hour: Int, _ minute: Int) -> Date {
        calendar.date(
            from: DateComponents(year: 2026, month: 11, day: day, hour: hour, minute: minute))
            ?? .distantPast
    }

    static let now = date(30, 10, 0)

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

    static func trip(
        _ id: String, _ vehicle: VehicleID, _ route: (String, String),
        at start: (day: Int, hour: Int, minute: Int), minutes: Int, kilometers: Double,
        energy: Double?
    ) -> Trip {
        let started = date(start.day, start.hour, start.minute)
        return Trip(
            id: TripID(id), vehicleID: vehicle, origin: route.0, destination: route.1,
            startedAt: started, endedAt: started.addingTimeInterval(TimeInterval(minutes * 60)),
            distance: Measurement(value: kilometers, unit: .kilometers), energyKWh: energy,
            startPercent: 82, endPercent: 78)
    }

    static let taycanTrips = [
        trip(
            "t1", taycanID, ("Home", "Office"), at: (30, 8, 10), minutes: 32,
            kilometers: 18.4, energy: 3.9),
        trip(
            "t2", taycanID, ("Office", "Home"), at: (29, 18, 5), minutes: 35,
            kilometers: 19.0, energy: 3.7),
        trip(
            "t3", taycanID, ("Home", "Sitges"), at: (28, 10, 0), minutes: 41,
            kilometers: 42.0, energy: 8.6),
        trip(
            "t4", taycanID, ("Sitges", "Home"), at: (28, 18, 30), minutes: 44,
            kilometers: 41.6, energy: 8.1),
        trip(
            "t5", taycanID, ("Home", "Girona"), at: (25, 9, 0), minutes: 68,
            kilometers: 102.0, energy: 21.4),
        trip(
            "t6", taycanID, ("Girona", "Home"), at: (25, 19, 0), minutes: 70,
            kilometers: 101.4, energy: 20.9),
        trip(
            "t7", taycanID, ("Home", "Montserrat"), at: (21, 9, 30), minutes: 58,
            kilometers: 61.8, energy: 13.6),
        trip(
            "t8", taycanID, ("Montserrat", "Home"), at: (21, 16, 0), minutes: 55,
            kilometers: 62.0, energy: 12.2),
    ]

    static let macanTrips = [
        trip(
            "m1", macanID, ("Home", "Gym"), at: (29, 7, 15), minutes: 18,
            kilometers: 6.2, energy: 1.4),
        trip(
            "m2", macanID, ("Gym", "Home"), at: (29, 8, 40), minutes: 17,
            kilometers: 6.0, energy: 1.2),
        trip(
            "m3", macanID, ("Home", "Castelldefels"), at: (26, 11, 0), minutes: 31,
            kilometers: 24.5, energy: 4.6),
        trip(
            "m4", macanID, ("Castelldefels", "Home"), at: (26, 17, 20), minutes: 34,
            kilometers: 24.8, energy: 4.9),
        trip(
            "m5", macanID, ("Home", "Sant Cugat"), at: (18, 9, 45), minutes: 29,
            kilometers: 21.0, energy: 4.0),
        trip(
            "m6", macanID, ("Home", "Badalona"), at: (10, 15, 10), minutes: 25,
            kilometers: 15.3, energy: nil),
    ]

    static func reading(_ trips: [Trip], isFromCache: Bool = false, readAt: Date = now)
        -> TripReading
    {
        TripReading(trips: trips, readAt: readAt, isFromCache: isFromCache)
    }
}

actor StubTripRepository: TripRepository {
    var results: [VehicleID: Result<TripReading, TaycanCompanionError>]
    var delay: Duration = .zero

    init(
        results: [VehicleID: Result<TripReading, TaycanCompanionError>] = [
            TripsFixtures.taycanID: .success(TripsFixtures.reading(TripsFixtures.taycanTrips)),
            TripsFixtures.macanID: .success(TripsFixtures.reading(TripsFixtures.macanTrips)),
        ]
    ) {
        self.results = results
    }

    func set(_ result: Result<TripReading, TaycanCompanionError>, for id: VehicleID) {
        results[id] = result
    }

    func setDelay(_ delay: Duration) { self.delay = delay }

    func trips(for id: VehicleID) async throws -> TripReading {
        if delay > .zero { try await Task.sleep(for: delay) }
        guard let result = results[id] else { throw TaycanCompanionError.unexpected }
        return try result.get()
    }
}

struct StubTripsGarage: VehicleRepository {
    func vehicles() async throws -> [Vehicle] { TripsFixtures.vehicles }
    func status(for id: VehicleID) async throws -> VehicleReading {
        throw TaycanCompanionError.unexpected
    }
}

@MainActor
func makeTripsModel(
    _ repository: StubTripRepository = StubTripRepository(), saved: VehicleID? = nil,
    locale: Locale = TripsFixtures.metric
) -> TripsModel {
    TripsModel(
        repository: repository, garage: StubTripsGarage(), savedSelection: saved,
        remember: { _ in },
        now: { TripsFixtures.now }, calendar: TripsFixtures.calendar, locale: { locale })
}

func spaced(_ text: String?) -> String? {
    text?.replacingOccurrences(of: "\u{202F}", with: " ")
}
