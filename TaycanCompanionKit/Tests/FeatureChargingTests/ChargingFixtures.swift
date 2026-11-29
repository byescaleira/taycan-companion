import FeatureCharging
import Foundation
import TaycanCompanionDomain

enum ChargingFixtures {
    static let taycanID = VehicleID("taycan-4s")
    static let macanID = VehicleID("macan-4-electric")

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

    static let now = date(29, 10, 0)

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

    static func reading(
        _ id: VehicleID = taycanID, phase: ChargingPhase = .idle, percent: Int = 78,
        charger: ChargerKind? = .homeAC, limit: Int = 80, power: Double? = nil,
        energy: Double? = nil, startedAt: Date? = nil, endsAt: Date? = nil,
        departure: DepartureSchedule? = nil, readAt: Date = now, isFromCache: Bool = false
    ) -> ChargingReading {
        ChargingReading(
            session: ChargingSession(
                vehicleID: id, phase: phase, charge: StateOfCharge(percent: percent),
                limit: ChargeLimit(percent: limit), charger: charger, powerKW: power,
                energyAddedKWh: energy, startedAt: startedAt, endsAt: endsAt, readAt: readAt),
            settings: ChargingSettings(limit: ChargeLimit(percent: limit), departure: departure),
            isFromCache: isFromCache)
    }

    static let charging = reading(
        phase: .charging, power: 11, energy: 0, startedAt: now,
        endsAt: now.addingTimeInterval(10.58 * 60))
}

actor StubChargingRepository: ChargingRepository {
    var readings: [VehicleID: Result<ChargingReading, TaycanCompanionError>]
    var startResult: Result<ChargingReading, TaycanCompanionError> = .success(
        ChargingFixtures.charging)
    var stopResult: Result<ChargingReading, TaycanCompanionError> = .success(
        ChargingFixtures.reading())
    var saveResult: Result<ChargingReading, TaycanCompanionError>?
    private(set) var reads = 0
    private(set) var saved: ChargingSettings?

    init(
        readings: [VehicleID: Result<ChargingReading, TaycanCompanionError>] = [
            ChargingFixtures.taycanID: .success(ChargingFixtures.reading()),
            ChargingFixtures.macanID: .success(
                ChargingFixtures.reading(
                    ChargingFixtures.macanID, percent: 18, charger: .unplugged)),
        ]
    ) {
        self.readings = readings
    }

    func set(_ result: Result<ChargingReading, TaycanCompanionError>, for id: VehicleID) {
        readings[id] = result
    }

    func setStart(_ result: Result<ChargingReading, TaycanCompanionError>) { startResult = result }
    func setStop(_ result: Result<ChargingReading, TaycanCompanionError>) { stopResult = result }
    func setSave(_ result: Result<ChargingReading, TaycanCompanionError>) { saveResult = result }

    func charging(for id: VehicleID) async throws -> ChargingReading {
        reads += 1
        guard let result = readings[id] else { throw TaycanCompanionError.unexpected }
        return try result.get()
    }

    func start(_ id: VehicleID) async throws -> ChargingReading { try startResult.get() }

    func stop(_ id: VehicleID) async throws -> ChargingReading { try stopResult.get() }

    func save(_ settings: ChargingSettings, for id: VehicleID) async throws -> ChargingReading {
        saved = settings
        if let saveResult { return try saveResult.get() }
        return ChargingFixtures.reading(
            id, phase: settings.activeDeparture == nil ? .idle : .scheduled,
            limit: settings.limit.percent, departure: settings.departure)
    }
}

struct StubGarage: VehicleRepository {
    func vehicles() async throws -> [Vehicle] { ChargingFixtures.vehicles }
    func status(for id: VehicleID) async throws -> VehicleReading {
        throw TaycanCompanionError.unexpected
    }
}

@MainActor
final class FakeActivities: ChargingActivityTracking {
    var areActivitiesEnabled = true
    var snapshots: [VehicleID: ChargingActivitySnapshot] = [:]
    var plans: [ChargingActivityPlan] = []
    var reconciled: Set<VehicleID>?

    func current(for id: VehicleID) -> ChargingActivitySnapshot? { snapshots[id] }

    func apply(
        _ plan: ChargingActivityPlan, attributes: ChargingActivityAttributes,
        state: ChargingActivitySnapshot
    ) async {
        plans.append(plan)
        switch plan {
        case .start, .update: snapshots[attributes.vehicleID] = state
        case .end: snapshots[attributes.vehicleID] = nil
        case .keep: break
        }
    }

    func reconcile(keeping charging: Set<VehicleID>) async {
        reconciled = charging
    }
}

@MainActor
func makeModel(
    repository: StubChargingRepository = StubChargingRepository(),
    activities: FakeActivities = FakeActivities(), saved: VehicleID? = nil,
    speed: ChargingSpeed = .realTime, now: Date = ChargingFixtures.now,
    locale: Locale = Locale(identifier: "en_US"), pollInterval: Duration = .seconds(10)
) -> ChargingModel {
    ChargingModel(
        repository: repository, garage: StubGarage(), activities: activities,
        savedSelection: saved, remember: { _ in }, speed: { speed }, now: { now },
        calendar: ChargingFixtures.calendar, locale: { locale }, pollInterval: pollInterval)
}

func spaced(_ text: String?) -> String? {
    text?.replacingOccurrences(of: "\u{202F}", with: " ")
}
