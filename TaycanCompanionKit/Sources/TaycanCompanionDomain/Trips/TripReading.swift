import Foundation

public struct TripReading: Hashable, Sendable {
    public let trips: [Trip]
    public let readAt: Date
    public let isFromCache: Bool

    public init(trips: [Trip], readAt: Date, isFromCache: Bool) {
        self.trips = trips
        self.readAt = readAt
        self.isFromCache = isFromCache
    }
}
