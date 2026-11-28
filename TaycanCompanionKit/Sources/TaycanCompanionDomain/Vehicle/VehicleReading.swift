import Foundation

public struct VehicleReading: Hashable, Sendable {
    public let status: VehicleStatus
    public let isFromCache: Bool

    public init(status: VehicleStatus, isFromCache: Bool) {
        self.status = status
        self.isFromCache = isFromCache
    }
}
