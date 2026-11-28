import Foundation
import Observation
import SwiftUI
import TaycanCompanionDomain

@MainActor @Observable
public final class FeatureFlags {
    public private(set) var overrides: [String: Bool]
    @ObservationIgnored private let defaults: UserDefaults

    public init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        overrides = defaults.dictionary(forKey: Key.overrides) as? [String: Bool] ?? [:]
    }

    public func isOn(_ flag: FeatureFlag) -> Bool {
        overrides[flag.rawValue] ?? flag.defaultValue
    }

    public func override(_ flag: FeatureFlag, _ value: Bool?) {
        overrides[flag.rawValue] = value
        defaults.set(overrides, forKey: Key.overrides)
    }

    private enum Key {
        static let overrides = "taycancompanion.flags.overrides"
    }
}

extension EnvironmentValues {
    @Entry public var featureFlags: FeatureFlags?
}

extension View {
    public func featureFlags(_ flags: FeatureFlags) -> some View {
        environment(flags).environment(\.featureFlags, flags)
    }
}
