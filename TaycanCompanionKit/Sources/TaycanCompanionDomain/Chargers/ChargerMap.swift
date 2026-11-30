import Foundation

public struct ChargerMap: Hashable, Sendable {
    public let chargers: [PublicCharger]
    public let destinations: [Destination]
    public let readAt: Date
    public let isFromCache: Bool

    public init(
        chargers: [PublicCharger], destinations: [Destination], readAt: Date, isFromCache: Bool
    ) {
        self.chargers = chargers
        self.destinations = destinations
        self.readAt = readAt
        self.isFromCache = isFromCache
    }

    public func nearest(to origin: Coordinate, kind: PublicChargerKind? = nil, limit: Int = 20)
        -> [PublicCharger]
    {
        let matching = chargers.filter { kind == nil || $0.kind == kind }
        let ranked: [(charger: PublicCharger, kilometers: Double)] = matching.map { charger in
            (charger, origin.distance(to: charger.coordinate).value)
        }
        let sorted = ranked.sorted { lhs, rhs in
            if lhs.kilometers == rhs.kilometers { return lhs.charger.name < rhs.charger.name }
            return lhs.kilometers < rhs.kilometers
        }
        return sorted.prefix(limit).map { $0.charger }
    }

    public var sortedDestinations: [Destination] {
        destinations.sorted { $0.roadDistance < $1.roadDistance }
    }
}
