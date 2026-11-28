import SwiftUI
import TaycanCompanionDomain

public enum AppSection: String, CaseIterable, Identifiable, Sendable {
    case vehicle, settings

    public var id: String { rawValue }

    public var title: String {
        switch self {
        case .vehicle: String(appLocalized: "Vehicle")
        case .settings: String(appLocalized: "Settings")
        }
    }

    public var systemImage: String {
        switch self {
        case .vehicle: "car.side"
        case .settings: "gearshape"
        }
    }

    public var role: TabRole? {
        switch self {
        case .vehicle, .settings: nil
        }
    }
}
