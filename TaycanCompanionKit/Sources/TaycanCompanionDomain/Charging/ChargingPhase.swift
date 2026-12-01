import Foundation

public enum ChargingPhase: String, Hashable, Sendable, Codable, CaseIterable {
    case idle, scheduled, charging, completed, interrupted

    public var isActive: Bool { self == .charging }
}
