import Foundation

public enum LockState: String, Hashable, Sendable, Codable, CaseIterable {
    case locked, unlocked
}
