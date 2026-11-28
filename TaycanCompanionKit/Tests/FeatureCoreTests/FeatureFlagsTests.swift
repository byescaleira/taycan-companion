import Foundation
import TaycanCompanionDomain
import Testing

@testable import FeatureCore

@MainActor
struct FeatureFlagsTests {
    private func defaults() throws -> UserDefaults {
        try #require(UserDefaults(suiteName: "FeatureFlagsTests.\(UUID().uuidString)"))
    }

    @Test func startsFromTheDefaultValue() throws {
        let flags = FeatureFlags(defaults: try defaults())
        for flag in FeatureFlag.allCases {
            #expect(flags.isOn(flag) == flag.defaultValue)
        }
    }

    @Test func overrideWinsAndCanBeCleared() throws {
        let flags = FeatureFlags(defaults: try defaults())
        flags.override(.guides, false)
        #expect(!flags.isOn(.guides))
        flags.override(.guides, nil)
        #expect(flags.isOn(.guides) == FeatureFlag.guides.defaultValue)
    }
}
