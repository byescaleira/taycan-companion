import Foundation

public struct TripID: Hashable, Sendable, Codable, RawRepresentable {
    public let rawValue: String

    public init(rawValue: String) {
        self.rawValue = rawValue
    }

    public init(_ rawValue: String) {
        self.rawValue = rawValue
    }
}

public struct Trip: Identifiable, Hashable, Sendable {
    public let id: TripID
    public let vehicleID: VehicleID
    public let origin: String
    public let destination: String
    public let startedAt: Date
    public let endedAt: Date
    public let distance: Measurement<UnitLength>
    public let energyKWh: Double?
    public let startPercent: Int?
    public let endPercent: Int?

    public init(
        id: TripID, vehicleID: VehicleID, origin: String, destination: String, startedAt: Date,
        endedAt: Date, distance: Measurement<UnitLength>, energyKWh: Double?,
        startPercent: Int?, endPercent: Int?
    ) {
        self.id = id
        self.vehicleID = vehicleID
        self.origin = origin
        self.destination = destination
        self.startedAt = startedAt
        self.endedAt = endedAt
        self.distance = distance
        self.energyKWh = energyKWh
        self.startPercent = startPercent
        self.endPercent = endPercent
    }

    public var kilometers: Double { distance.converted(to: .kilometers).value }

    public var consumptionKWhPer100Km: Double? {
        guard let energyKWh, kilometers > 0 else { return nil }
        return energyKWh / kilometers * 100
    }

    public var duration: Duration { .seconds(max(endedAt.timeIntervalSince(startedAt), 0)) }
}
