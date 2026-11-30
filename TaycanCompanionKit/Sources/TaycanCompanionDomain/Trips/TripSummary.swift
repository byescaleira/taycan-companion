import Foundation

public struct TripSummary: Hashable, Sendable {
    public let distance: Measurement<UnitLength>
    public let count: Int
    public let averageKWhPer100Km: Double?

    public init(distance: Measurement<UnitLength>, count: Int, averageKWhPer100Km: Double?) {
        self.distance = distance
        self.count = count
        self.averageKWhPer100Km = averageKWhPer100Km
    }

    public static func make(trips: [Trip]) -> TripSummary {
        let kilometers = trips.reduce(0) { $0 + $1.kilometers }
        let measured = trips.filter { $0.consumptionKWhPer100Km != nil }
        let measuredKilometers = measured.reduce(0) { $0 + $1.kilometers }
        let energy = measured.reduce(0) { $0 + ($1.energyKWh ?? 0) }
        let average = measuredKilometers > 0 ? energy / measuredKilometers * 100 : nil
        return TripSummary(
            distance: Measurement(value: kilometers, unit: .kilometers), count: trips.count,
            averageKWhPer100Km: average)
    }
}
