import Foundation
import TaycanCompanionDomain

public enum DemoCharger: String, CaseIterable, Identifiable, Sendable {
    case unplugged, homeAC, fastDC

    public var id: String { rawValue }

    public var title: String {
        switch self {
        case .unplugged: String(appLocalized: "Unplugged")
        case .homeAC: String(appLocalized: "Home (11 kW)")
        case .fastDC: String(appLocalized: "Fast charger")
        }
    }
}

public enum DemoSpeed: String, CaseIterable, Identifiable, Sendable {
    case realTime, fast

    public var id: String { rawValue }

    public var title: String {
        switch self {
        case .realTime: String(appLocalized: "Real time")
        case .fast: String(appLocalized: "Fast")
        }
    }
}

public struct DemoVehicle: Identifiable, Equatable, Sendable {
    public let id: String
    public let name: String
    public var charger: DemoCharger

    public init(id: String, name: String, charger: DemoCharger) {
        self.id = id
        self.name = name
        self.charger = charger
    }

    public var chargerLabel: String {
        String(appLocalized: "\(name) charger")
    }
}
