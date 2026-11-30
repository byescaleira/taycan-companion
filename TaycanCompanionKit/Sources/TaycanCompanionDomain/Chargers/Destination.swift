import Foundation

public struct DestinationID: Hashable, Sendable, Codable, RawRepresentable {
    public let rawValue: String

    public init(rawValue: String) {
        self.rawValue = rawValue
    }

    public init(_ rawValue: String) {
        self.rawValue = rawValue
    }
}

public struct RouteCharger: Hashable, Sendable {
    public let chargerID: ChargerID
    public let distanceFromStart: Measurement<UnitLength>

    public init(chargerID: ChargerID, distanceFromStart: Measurement<UnitLength>) {
        self.chargerID = chargerID
        self.distanceFromStart = distanceFromStart
    }
}

public struct Destination: Identifiable, Hashable, Sendable {
    public let id: DestinationID
    public let name: String
    public let coordinate: Coordinate
    public let roadDistance: Measurement<UnitLength>
    public let stops: [RouteCharger]

    public init(
        id: DestinationID, name: String, coordinate: Coordinate,
        roadDistance: Measurement<UnitLength>, stops: [RouteCharger]
    ) {
        self.id = id
        self.name = name
        self.coordinate = coordinate
        self.roadDistance = roadDistance
        self.stops = stops
    }
}
