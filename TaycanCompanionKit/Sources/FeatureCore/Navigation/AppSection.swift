import SwiftUI
import TaycanCompanionDomain

public enum AppSection: String, CaseIterable, Identifiable, Sendable {
    case vehicle, charging, trips, map, settings

    public var id: String { rawValue }

    public var title: String {
        switch self {
        case .vehicle: String(appLocalized: "Vehicle")
        case .charging: String(appLocalized: "Charging")
        case .trips: String(appLocalized: "Trips")
        case .map: String(appLocalized: "Map")
        case .settings: String(appLocalized: "Settings")
        }
    }

    public var systemImage: String {
        switch self {
        case .vehicle: "car.side"
        case .charging: "bolt.car"
        case .trips: "road.lanes"
        case .map: "map"
        case .settings: "gearshape"
        }
    }

    public var role: TabRole? {
        switch self {
        case .vehicle, .charging, .trips, .map, .settings: nil
        }
    }
}
