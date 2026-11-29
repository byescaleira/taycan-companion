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

@MainActor
struct DemoChargingTests {
    private func settings() throws -> SettingsModel {
        SettingsModel(
            defaults: try #require(
                UserDefaults(suiteName: "DemoChargingTests.\(UUID().uuidString)")),
            languageSetting: LanguageSetting())
    }

    private let vehicles = [
        DemoVehicle(id: "taycan-4s", name: "Taycan 4S", charger: .homeAC),
        DemoVehicle(id: "macan-4-electric", name: "Macan 4 Electric", charger: .unplugged),
    ]

    @Test func loadingTheDemoDoesNotSendChanges() throws {
        let settings = try settings()
        var sent = 0
        settings.onSpeedChange = { _ in sent += 1 }
        settings.onChargerChange = { _, _ in sent += 1 }
        settings.loadDemo(speed: .fast, vehicles: vehicles)
        #expect(sent == 0)
        #expect(settings.speed == .fast)
        #expect(
            settings.demoVehicles.map(\.chargerLabel) == [
                "Taycan 4S charger", "Macan 4 Electric charger",
            ])
    }

    @Test func choosingAChargerReachesTheSimulatedCar() throws {
        let settings = try settings()
        settings.loadDemo(speed: .realTime, vehicles: vehicles)
        var received: [String] = []
        settings.onChargerChange = { charger, id in received.append("\(id)=\(charger.rawValue)") }
        settings.setCharger(.fastDC, for: "macan-4-electric")
        settings.setCharger(.fastDC, for: "macan-4-electric")
        #expect(received == ["macan-4-electric=fastDC"])
        #expect(settings.demoVehicles.last?.charger == .fastDC)
    }

    @Test func choosingASpeedReachesTheSimulation() throws {
        let settings = try settings()
        var received: [DemoSpeed] = []
        settings.onSpeedChange = { received.append($0) }
        settings.setSpeed(.fast)
        #expect(received == [.fast])
    }

    @Test func demoNamesMatchTheSimulation() {
        #expect(DemoCharger.allCases.map(\.rawValue) == ["unplugged", "homeAC", "fastDC"])
        #expect(DemoCharger.allCases.map(\.title) == ["Unplugged", "Home (11 kW)", "Fast charger"])
        #expect(DemoSpeed.allCases.map(\.title) == ["Real time", "Fast"])
    }
}
