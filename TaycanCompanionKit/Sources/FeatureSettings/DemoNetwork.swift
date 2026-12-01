import Foundation
import TaycanCompanionDomain

public enum DemoNetwork: String, CaseIterable, Identifiable, Sendable {
    case normal, slow, offline, serverError

    public var id: String { rawValue }

    public var title: String {
        switch self {
        case .normal: String(appLocalized: "Normal")
        case .slow: String(appLocalized: "Slow")
        case .offline: String(appLocalized: "Offline")
        case .serverError: String(appLocalized: "Server error")
        }
    }
}
