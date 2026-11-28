import Foundation

public protocol VehicleRepository: Sendable {
    func vehicles() async throws -> [Vehicle]
    func status(for id: VehicleID) async throws -> VehicleReading
}
