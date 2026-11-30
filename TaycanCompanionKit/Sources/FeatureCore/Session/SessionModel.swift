import Observation
import TaycanCompanionDomain

@MainActor @Observable
public final class SessionModel {
    public let vehicles: any VehicleRepository
    public let charging: any ChargingRepository
    public let trips: any TripRepository
    public let chargers: any ChargerRepository
    public private(set) var generation = 0

    public init(
        vehicles: any VehicleRepository, charging: any ChargingRepository,
        trips: any TripRepository, chargers: any ChargerRepository
    ) {
        self.vehicles = vehicles
        self.charging = charging
        self.trips = trips
        self.chargers = chargers
    }

    public func reload() {
        generation += 1
    }
}
