import Foundation

public protocol TripRepository: Sendable {
    func trips(for id: VehicleID) async throws -> TripReading
}
