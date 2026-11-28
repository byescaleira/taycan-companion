import Foundation
import TaycanCompanionDomain
import Testing

@testable import FeatureSettings

@MainActor
struct DemoSectionTests {
    private func settings() throws -> SettingsModel {
        SettingsModel(
            defaults: try #require(
                UserDefaults(suiteName: "DemoSectionTests.\(UUID().uuidString)")),
            languageSetting: LanguageSetting())
    }

    @Test func startsOnTheNormalNetwork() throws {
        #expect(try settings().network == .normal)
    }

    @Test func choosingANetworkReachesTheSimulatedConnection() throws {
        let settings = try settings()
        var received: [DemoNetwork] = []
        settings.onNetworkChange = { received.append($0) }
        settings.network = .offline
        settings.network = .serverError
        #expect(received == [.offline, .serverError])
    }

    @Test func networkNamesMatchTheSimulatedScenarios() {
        #expect(
            DemoNetwork.allCases.map(\.rawValue) == ["normal", "slow", "offline", "serverError"])
        #expect(DemoNetwork.allCases.map(\.title) == ["Normal", "Slow", "Offline", "Server error"])
    }
}
