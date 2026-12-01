import Foundation
import Synchronization

public final class ChargingCommands: Sendable {
    public typealias Stop = @Sendable (VehicleID) async throws -> Void

    public static let shared = ChargingCommands()

    private let handler = Mutex<Stop?>(nil)

    public init() {}

    public func register(stop: @escaping Stop) {
        handler.withLock { $0 = stop }
    }

    public func stop(_ id: VehicleID) async throws {
        guard let stop = handler.withLock({ $0 }) else { throw TaycanCompanionError.unexpected }
        try await stop(id)
    }
}
