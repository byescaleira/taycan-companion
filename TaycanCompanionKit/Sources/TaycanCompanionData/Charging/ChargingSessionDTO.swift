import Foundation
import TaycanCompanionDomain

struct ChargingSessionDTO: Codable, Sendable, Equatable {
    struct Departure: Codable, Sendable, Equatable {
        let hour: Int
        let minute: Int
        let enabled: Bool

        init(_ schedule: DepartureSchedule) {
            hour = schedule.hour
            minute = schedule.minute
            enabled = schedule.isEnabled
        }

        var schedule: DepartureSchedule {
            DepartureSchedule(hour: hour, minute: minute, isEnabled: enabled)
        }
    }

    let vehicleId: String
    let phase: String
    let stateOfChargePercent: Int
    let limitPercent: Int
    let charger: String?
    let powerKw: Double?
    let energyAddedKwh: Double?
    let startedAt: Date?
    let endsAt: Date?
    let readAt: Date
    let departure: Departure?

    init(_ reading: ChargingReading) {
        let session = reading.session
        vehicleId = session.vehicleID.rawValue
        phase = session.phase.rawValue
        stateOfChargePercent = session.charge.percent
        limitPercent = session.limit.percent
        charger = session.charger.map(Self.wire)
        powerKw = session.powerKW
        energyAddedKwh = session.energyAddedKWh
        startedAt = session.startedAt
        endsAt = session.endsAt
        readAt = session.readAt
        departure = reading.settings.departure.map(Departure.init)
    }

    func reading(isFromCache: Bool) throws -> ChargingReading {
        guard let phase = ChargingPhase(rawValue: phase) else {
            throw TaycanCompanionError.decoding
        }
        let limit = ChargeLimit(percent: limitPercent)
        let session = ChargingSession(
            vehicleID: VehicleID(vehicleId), phase: phase,
            charge: StateOfCharge(percent: stateOfChargePercent), limit: limit,
            charger: charger.flatMap(Self.kind), powerKW: powerKw,
            energyAddedKWh: energyAddedKwh, startedAt: startedAt, endsAt: endsAt, readAt: readAt)
        return ChargingReading(
            session: session,
            settings: ChargingSettings(limit: limit, departure: departure?.schedule),
            isFromCache: isFromCache)
    }

    static func wire(_ charger: ChargerKind) -> String {
        switch charger {
        case .unplugged: "unplugged"
        case .homeAC: "home_ac"
        case .fastDC: "fast_dc"
        }
    }

    static func kind(_ wire: String) -> ChargerKind? {
        switch wire {
        case "unplugged": .unplugged
        case "home_ac": .homeAC
        case "fast_dc": .fastDC
        default: nil
        }
    }
}

struct ChargingSettingsDTO: Encodable, Sendable, Equatable {
    let limitPercent: Int
    let departure: ChargingSessionDTO.Departure?

    init(_ settings: ChargingSettings) {
        limitPercent = settings.limit.percent
        departure = settings.departure.map(ChargingSessionDTO.Departure.init)
    }
}
