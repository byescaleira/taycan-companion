import Foundation
import TaycanCompanionDomain

public actor ChargingSimulator {
    private let file: URL?
    private let calendar: Calendar
    private var state: State

    public init(folder: URL? = nil, calendar: Calendar = .current) {
        file = folder?.appending(path: "charging-state.json")
        self.calendar = calendar
        if let file, let data = try? Data(contentsOf: file),
            let saved = try? JSONDecoder().decode(State.self, from: data)
        {
            state = saved
        } else {
            state = State(speed: .realTime, cars: Self.seed())
        }
    }

    public static var applicationSupportFolder: URL {
        URL.applicationSupportDirectory.appending(path: "MockBFF")
    }

    public static func applicationSupport() -> ChargingSimulator {
        ChargingSimulator(folder: applicationSupportFolder)
    }

    public var speed: ChargingSpeed { state.speed }

    public func setSpeed(_ speed: ChargingSpeed, at now: Date) {
        guard speed != state.speed else { return }
        for id in state.cars.keys {
            advance(id, to: now)
            rebase(id, at: now)
        }
        state.speed = speed
        for id in state.cars.keys { plan(id, at: now) }
        persist()
    }

    public func charger(for id: VehicleID) -> ChargerKind? {
        state.cars[id.rawValue]?.charger
    }

    public func setCharger(_ charger: ChargerKind, for id: VehicleID, at now: Date) {
        guard var car = state.cars[id.rawValue], car.charger != charger else { return }
        advance(id.rawValue, to: now)
        car = state.cars[id.rawValue] ?? car
        if car.phase == .charging {
            let percent = currentPercent(car, at: now)
            if charger.isPlugged {
                car.startPercent = percent
                car.startedAt = now
            } else {
                car.phase = .interrupted
                car.restPercent = percent
                car.endedAt = now
            }
        }
        car.charger = charger
        state.cars[id.rawValue] = car
        plan(id.rawValue, at: now)
        persist()
    }

    public func session(for id: VehicleID, at now: Date) throws -> (
        ChargingSession, ChargingSettings
    ) {
        guard state.cars[id.rawValue] != nil else { throw TaycanCompanionError.missingRecord }
        advance(id.rawValue, to: now)
        return describe(id, at: now)
    }

    public func start(_ id: VehicleID, at now: Date) throws -> (ChargingSession, ChargingSettings) {
        guard state.cars[id.rawValue] != nil else { throw TaycanCompanionError.missingRecord }
        advance(id.rawValue, to: now)
        guard var car = state.cars[id.rawValue] else { throw TaycanCompanionError.missingRecord }
        guard car.phase != .charging else { return describe(id, at: now) }
        guard car.charger.isPlugged else { throw TaycanCompanionError.notPluggedIn }
        guard car.restPercent < Double(car.limit) else {
            throw TaycanCompanionError.atLimit(car.limit)
        }
        car.phase = .charging
        car.startPercent = car.restPercent
        car.startedAt = now
        car.endedAt = nil
        car.plannedStart = nil
        state.cars[id.rawValue] = car
        persist()
        return describe(id, at: now)
    }

    public func stop(_ id: VehicleID, at now: Date) throws -> (ChargingSession, ChargingSettings) {
        guard state.cars[id.rawValue] != nil else { throw TaycanCompanionError.missingRecord }
        advance(id.rawValue, to: now)
        guard var car = state.cars[id.rawValue] else { throw TaycanCompanionError.missingRecord }
        if car.phase == .charging {
            car.restPercent = currentPercent(car, at: now)
            car.endedAt = now
        }
        car.phase = .idle
        car.plannedStart = nil
        state.cars[id.rawValue] = car
        persist()
        return describe(id, at: now)
    }

    public func save(
        limitPercent: Int, departure: DepartureSchedule?, for id: VehicleID, at now: Date
    ) throws -> (ChargingSession, ChargingSettings) {
        guard state.cars[id.rawValue] != nil else { throw TaycanCompanionError.missingRecord }
        guard ChargeLimit.isValid(limitPercent) else { throw TaycanCompanionError.invalidLimit }
        advance(id.rawValue, to: now)
        guard var car = state.cars[id.rawValue] else { throw TaycanCompanionError.missingRecord }
        if car.phase == .charging {
            car.startPercent = currentPercent(car, at: now)
            car.startedAt = now
        }
        car.limit = limitPercent
        car.departure = departure
        state.cars[id.rawValue] = car
        advance(id.rawValue, to: now)
        plan(id.rawValue, at: now)
        persist()
        return describe(id, at: now)
    }

    public func reading(for id: VehicleID, at now: Date) -> (
        percent: Int, plug: PlugState, endsAt: Date?
    )? {
        guard state.cars[id.rawValue] != nil else { return nil }
        advance(id.rawValue, to: now)
        let (session, _) = describe(id, at: now)
        let plug: PlugState =
            session.phase == .charging ? .charging : (session.isPlugged ? .pluggedIn : .unplugged)
        return (session.charge.percent, plug, session.phase == .charging ? session.endsAt : nil)
    }

    private func describe(_ id: VehicleID, at now: Date) -> (ChargingSession, ChargingSettings) {
        let car = state.cars[id.rawValue] ?? Self.fallback
        let spec = car.spec.vehicleSpec
        let percent = car.phase == .charging ? currentPercent(car, at: now) : car.restPercent
        let limit = ChargeLimit(percent: car.limit)
        let settings = ChargingSettings(limit: limit, departure: car.departure)
        let charging = car.phase == .charging
        let toLimit = ChargingCurve.duration(
            from: car.startPercent, to: Double(car.limit), charger: car.charger, spec: spec,
            speed: state.speed)
        let endsAt: Date? =
            switch car.phase {
            case .charging:
                if let startedAt = car.startedAt, let toLimit {
                    startedAt.addingTimeInterval(toLimit.seconds)
                } else {
                    nil
                }
            case .completed, .interrupted: car.endedAt
            case .scheduled, .idle: nil
            }
        let tracksEnergy = car.phase != .idle && car.phase != .scheduled
        let session = ChargingSession(
            vehicleID: id, phase: car.phase, charge: StateOfCharge(percent: Int(percent)),
            limit: limit, charger: car.charger,
            powerKW: charging
                ? ChargingCurve.power(percent: percent, charger: car.charger, spec: spec) : nil,
            energyAddedKWh: tracksEnergy
                ? ChargingCurve.energy(from: car.startPercent, to: percent, spec: spec) : nil,
            startedAt: tracksEnergy ? car.startedAt : nil, endsAt: endsAt, readAt: now)
        return (session, settings)
    }

    private func advance(_ key: String, to now: Date) {
        guard var car = state.cars[key] else { return }
        let spec = car.spec.vehicleSpec
        if car.phase == .scheduled, let planned = car.plannedStart, now >= planned {
            car.phase = .charging
            car.startPercent = car.restPercent
            car.startedAt = planned
            car.plannedStart = nil
        }
        if car.phase == .charging, let startedAt = car.startedAt {
            let toLimit = ChargingCurve.duration(
                from: car.startPercent, to: Double(car.limit), charger: car.charger, spec: spec,
                speed: state.speed)
            if let toLimit, now.timeIntervalSince(startedAt) >= toLimit.seconds {
                car.phase = .completed
                car.restPercent = max(Double(car.limit), car.startPercent)
                car.endedAt = startedAt.addingTimeInterval(toLimit.seconds)
            }
        }
        if state.cars[key] != car {
            state.cars[key] = car
            persist()
        }
    }

    private func rebase(_ key: String, at now: Date) {
        guard var car = state.cars[key], car.phase == .charging else { return }
        car.startPercent = currentPercent(car, at: now)
        car.startedAt = now
        state.cars[key] = car
    }

    private func plan(_ key: String, at now: Date) {
        guard var car = state.cars[key], car.phase != .charging else { return }
        let estimate = ChargingEstimate.make(
            percent: Int(car.restPercent), limit: ChargeLimit(percent: car.limit),
            charger: car.charger, departure: car.departure, spec: car.spec.vehicleSpec, now: now,
            calendar: calendar, speed: state.speed)
        if let startsAt = estimate?.startsAt, car.charger.isPlugged,
            car.restPercent < Double(car.limit)
        {
            car.phase = .scheduled
            car.plannedStart = startsAt
        } else if car.phase == .scheduled {
            car.phase = .idle
            car.plannedStart = nil
        }
        state.cars[key] = car
        advance(key, to: now)
    }

    private func currentPercent(_ car: Car, at now: Date) -> Double {
        guard car.phase == .charging, let startedAt = car.startedAt else { return car.restPercent }
        return ChargingCurve.percent(
            after: .seconds(max(now.timeIntervalSince(startedAt), 0)), from: car.startPercent,
            limit: ChargeLimit(percent: car.limit), charger: car.charger,
            spec: car.spec.vehicleSpec, speed: state.speed)
    }

    private func persist() {
        guard let file else { return }
        try? FileManager.default.createDirectory(
            at: file.deletingLastPathComponent(), withIntermediateDirectories: true)
        try? JSONEncoder().encode(state).write(to: file, options: .atomic)
    }
}
