import Foundation
import TaycanCompanionDomain

struct TripListDTO: Codable, Sendable, Equatable {
    let vehicleId: String
    let readAt: Date
    let trips: [TripDTO]

    func reading(isFromCache: Bool) -> TripReading {
        let id = VehicleID(vehicleId)
        let trips = trips.map { $0.trip(for: id) }.sorted { $0.startedAt > $1.startedAt }
        return TripReading(trips: trips, readAt: readAt, isFromCache: isFromCache)
    }
}

struct TripDTO: Codable, Sendable, Equatable {
    let id: String
    let origin: String
    let destination: String
    let startedAt: Date
    let endedAt: Date
    let distanceKm: Double
    let energyKwh: Double?
    let startPercent: Int?
    let endPercent: Int?

    func trip(for vehicleID: VehicleID) -> Trip {
        Trip(
            id: TripID(id), vehicleID: vehicleID, origin: origin, destination: destination,
            startedAt: startedAt, endedAt: endedAt,
            distance: Measurement(value: distanceKm, unit: .kilometers), energyKWh: energyKwh,
            startPercent: startPercent, endPercent: endPercent)
    }
}
