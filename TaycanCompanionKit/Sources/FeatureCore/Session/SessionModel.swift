import Observation
import TaycanCompanionDomain

@MainActor @Observable
public final class SessionModel {
    public let vehicles: any VehicleRepository
    public let charging: any ChargingRepository
    public private(set) var generation = 0

    public init(vehicles: any VehicleRepository, charging: any ChargingRepository) {
        self.vehicles = vehicles
        self.charging = charging
    }

    public func reload() {
        generation += 1
    }
}
