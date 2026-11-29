import Foundation

public struct ChargingSession: Hashable, Sendable {
    public let vehicleID: VehicleID
    public let phase: ChargingPhase
    public let charge: StateOfCharge
    public let limit: ChargeLimit
    public let charger: ChargerKind?
    public let powerKW: Double?
    public let energyAddedKWh: Double?
    public let startedAt: Date?
    public let endsAt: Date?
    public let readAt: Date

    public init(
        vehicleID: VehicleID, phase: ChargingPhase, charge: StateOfCharge, limit: ChargeLimit,
        charger: ChargerKind?, powerKW: Double? = nil, energyAddedKWh: Double? = nil,
        startedAt: Date? = nil, endsAt: Date? = nil, readAt: Date
    ) {
        self.vehicleID = vehicleID
        self.phase = phase
        self.charge = charge
        self.limit = limit
        self.charger = charger
        self.powerKW = powerKW
        self.energyAddedKWh = energyAddedKWh
        self.startedAt = startedAt
        self.endsAt = endsAt
        self.readAt = readAt
    }

    public var isPlugged: Bool { charger?.isPlugged ?? false }

    public var isAtLimit: Bool { charge.percent >= limit.percent }

    public var canStart: Bool {
        isPlugged && !isAtLimit && phase != .charging
    }
}
