import Foundation

public struct ChargerID: Hashable, Sendable, Codable, RawRepresentable, Identifiable {
    public let rawValue: String

    public var id: String { rawValue }

    public init(rawValue: String) {
        self.rawValue = rawValue
    }

    public init(_ rawValue: String) {
        self.rawValue = rawValue
    }
}

public enum PublicChargerKind: String, Hashable, Sendable, CaseIterable {
    case fastDC, ac
}

public struct PublicCharger: Identifiable, Hashable, Sendable {
    public let id: ChargerID
    public let name: String
    public let coordinate: Coordinate
    public let kind: PublicChargerKind
    public let powerKW: Double
    public let connectors: [String]
    public let freeSpots: Int?
    public let totalSpots: Int
    public let readAt: Date

    public init(
        id: ChargerID, name: String, coordinate: Coordinate, kind: PublicChargerKind,
        powerKW: Double, connectors: [String], freeSpots: Int?, totalSpots: Int, readAt: Date
    ) {
        self.id = id
        self.name = name
        self.coordinate = coordinate
        self.kind = kind
        self.powerKW = powerKW
        self.connectors = connectors
        self.freeSpots = freeSpots
        self.totalSpots = totalSpots
        self.readAt = readAt
    }

    public var curve: ChargerKind {
        switch kind {
        case .fastDC: .fastDC
        case .ac: .homeAC
        }
    }

    public func capKW(for spec: VehicleSpec) -> Double {
        switch kind {
        case .fastDC: powerKW
        case .ac: min(powerKW, spec.maxACChargingKW)
        }
    }

    public func timeTo(_ target: Double, from percent: Double, spec: VehicleSpec) -> Duration? {
        ChargingCurve.duration(
            from: percent, to: target, charger: curve, spec: spec, capKW: capKW(for: spec))
    }
}
