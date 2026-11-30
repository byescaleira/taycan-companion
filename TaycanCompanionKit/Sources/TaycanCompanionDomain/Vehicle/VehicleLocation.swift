import Foundation

public struct VehicleLocation: Hashable, Sendable {
    public let coordinate: Coordinate
    public let name: String

    public init(coordinate: Coordinate, name: String) {
        self.coordinate = coordinate
        self.name = name
    }
}
