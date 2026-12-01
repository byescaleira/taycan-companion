import Foundation

public enum PlugState: String, Hashable, Sendable, Codable, CaseIterable {
    case unplugged, pluggedIn, charging

    public var isPlugged: Bool { self != .unplugged }
}
