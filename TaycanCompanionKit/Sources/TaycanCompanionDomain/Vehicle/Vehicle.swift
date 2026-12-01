import Foundation

public struct VehicleID: Hashable, Sendable, Codable, RawRepresentable {
    public let rawValue: String

    public init(rawValue: String) {
        self.rawValue = rawValue
    }

    public init(_ rawValue: String) {
        self.rawValue = rawValue
    }
}

public struct Vehicle: Identifiable, Hashable, Sendable {
    public let id: VehicleID
    public let displayName: String
    public let modelLine: String
    public let modelYear: Int
    public let spec: VehicleSpec
    public let paint: PaintColor

    public init(
        id: VehicleID, displayName: String, modelLine: String, modelYear: Int, spec: VehicleSpec,
        paint: PaintColor = .neutral
    ) {
        self.id = id
        self.displayName = displayName
        self.modelLine = modelLine
        self.modelYear = modelYear
        self.spec = spec
        self.paint = paint
    }
}
