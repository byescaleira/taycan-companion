import Foundation

public enum ChargeLight: Hashable, Sendable, CaseIterable {
    case off, on, charging, stale

    public static func make(plug: PlugState, phase: ChargingPhase?, isStale: Bool) -> ChargeLight {
        if isStale { return .stale }
        if phase == .charging || plug == .charging { return .charging }
        return plug.isPlugged ? .on : .off
    }

    public var isLit: Bool { self != .off }
    public var pulses: Bool { self == .charging }
}
