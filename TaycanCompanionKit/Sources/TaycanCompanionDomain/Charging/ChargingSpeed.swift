import Foundation

public enum ChargingSpeed: String, Hashable, Sendable, Codable, CaseIterable {
    case realTime, fast

    public var factor: Double {
        switch self {
        case .realTime: 1
        case .fast: 60
        }
    }
}
