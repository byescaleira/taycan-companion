import Foundation

public struct VehicleStatus: Hashable, Sendable {
    public let vehicleID: VehicleID
    public let readAt: Date
    public let charge: StateOfCharge
    public let estimatedRange: Measurement<UnitLength>
    public let plug: PlugState
    public let lock: LockState
    public let cabin: CabinState
    public let odometer: Measurement<UnitLength>
    public let tires: TirePressures
    public let chargingEndsAt: Date?
    public let location: VehicleLocation?

    public init(
        vehicleID: VehicleID, readAt: Date, charge: StateOfCharge,
        estimatedRange: Measurement<UnitLength>, plug: PlugState, lock: LockState,
        cabin: CabinState, odometer: Measurement<UnitLength>, tires: TirePressures,
        chargingEndsAt: Date? = nil, location: VehicleLocation? = nil
    ) {
        self.vehicleID = vehicleID
        self.readAt = readAt
        self.charge = charge
        self.estimatedRange = estimatedRange
        self.plug = plug
        self.lock = lock
        self.cabin = cabin
        self.odometer = odometer
        self.tires = tires
        self.chargingEndsAt = chargingEndsAt
        self.location = location
    }
}
