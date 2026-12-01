import Foundation

public protocol ChargingRepository: Sendable {
    func charging(for id: VehicleID) async throws -> ChargingReading
    func start(_ id: VehicleID) async throws -> ChargingReading
    func stop(_ id: VehicleID) async throws -> ChargingReading
    func save(_ settings: ChargingSettings, for id: VehicleID) async throws -> ChargingReading
}
