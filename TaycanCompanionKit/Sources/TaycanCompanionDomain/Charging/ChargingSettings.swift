import Foundation

public struct ChargingSettings: Hashable, Sendable, Codable {
    public let limit: ChargeLimit
    public let departure: DepartureSchedule?

    public init(limit: ChargeLimit = .default, departure: DepartureSchedule? = nil) {
        self.limit = limit
        self.departure = departure
    }

    public var activeDeparture: DepartureSchedule? {
        departure?.isEnabled == true ? departure : nil
    }
}
