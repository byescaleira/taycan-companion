import Observation
import TaycanCompanionDomain

@MainActor @Observable
public final class SessionModel {
    public let vehicles: any VehicleRepository
    public private(set) var generation = 0

    public init(vehicles: any VehicleRepository) {
        self.vehicles = vehicles
    }

    public func reload() {
        generation += 1
    }
}
