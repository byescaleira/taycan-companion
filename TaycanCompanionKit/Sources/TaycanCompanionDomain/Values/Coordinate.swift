import Foundation

public struct Coordinate: Hashable, Sendable {
    static let earthRadiusKm = 6371.0
    public let latitude: Double
    public let longitude: Double

    public init(latitude: Double, longitude: Double) {
        self.latitude = latitude
        self.longitude = longitude
    }

    public func distance(to other: Coordinate) -> Measurement<UnitLength> {
        let fromLatitude = latitude * .pi / 180
        let toLatitude = other.latitude * .pi / 180
        let deltaLatitude = (other.latitude - latitude) * .pi / 180
        let deltaLongitude = (other.longitude - longitude) * .pi / 180
        let chord =
            sin(deltaLatitude / 2) * sin(deltaLatitude / 2) + cos(fromLatitude) * cos(toLatitude)
            * sin(deltaLongitude / 2) * sin(deltaLongitude / 2)
        let angle = 2 * atan2(sqrt(chord), sqrt(1 - chord))
        return Measurement(value: Self.earthRadiusKm * angle, unit: .kilometers)
    }
}
