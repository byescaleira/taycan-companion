import Foundation

public enum ChargerKind: String, Hashable, Sendable, Codable, CaseIterable {
    case unplugged, homeAC, fastDC

    public var isPlugged: Bool { self != .unplugged }
}
