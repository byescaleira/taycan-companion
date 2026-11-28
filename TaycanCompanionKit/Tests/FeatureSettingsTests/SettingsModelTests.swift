import FeatureCore
import Foundation
import TaycanCompanionDomain
import Testing

@testable import FeatureSettings

@MainActor
struct SettingsModelTests {
    private func defaults() throws -> UserDefaults {
        try #require(UserDefaults(suiteName: "SettingsModelTests.\(UUID().uuidString)"))
    }

    @Test func startsWithTheSystemLookAndLanguage() throws {
        let settings = SettingsModel(defaults: try defaults(), languageSetting: LanguageSetting())
        #expect(settings.appearance == .system)
        #expect(settings.language == .system)
    }

    @Test func persistsTheChoices() throws {
        let defaults = try defaults()
        let language = LanguageSetting()
        let settings = SettingsModel(defaults: defaults, languageSetting: language)
        settings.appearance = .dark
        settings.language = .portuguese
        #expect(language.language == .portuguese)
        let reopened = SettingsModel(defaults: defaults, languageSetting: LanguageSetting())
        #expect(reopened.appearance == .dark)
        #expect(reopened.language == .portuguese)
    }

    @Test func readsVersionAndLinksFromTheInfoDictionary() {
        let info = AppInfo(info: [
            "CFBundleShortVersionString": "1.2", "CFBundleVersion": "7",
            "TaycanCompanionPrivacyURL": "https://example.com/privacy",
            "TaycanCompanionHelpURL": "",
        ])
        #expect(info.version == "1.2 (7)")
        #expect(info.links.map(\.kind) == [.privacy])
    }
}
