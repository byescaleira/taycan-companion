import Foundation
import TaycanCompanionDomain

public struct Route: Hashable, Sendable {
    public enum Kind: Hashable, Sendable {
        case trip(Trip, cachedAt: Date?)
    }

    public let kind: Kind

    public init(_ kind: Kind) {
        self.kind = kind
    }

    public static func trip(_ trip: Trip, cachedAt: Date?) -> Route {
        Route(.trip(trip, cachedAt: cachedAt))
    }
}
