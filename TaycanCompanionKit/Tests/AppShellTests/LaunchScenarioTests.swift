#if DEBUG
    import Foundation
    import TaycanCompanionData
    import TaycanCompanionDomain
    import TaycanCompanionMock
    import Testing

    @testable import AppShell

    @MainActor
    struct LaunchScenarioTests {
        private func defaults(_ values: [String: Any]) -> UserDefaults {
            let name = "LaunchScenarioTests.\(UUID().uuidString)"
            let defaults = UserDefaults(suiteName: name) ?? .standard
            defaults.removePersistentDomain(forName: name)
            for (key, value) in values { defaults.set(value, forKey: key) }
            return defaults
        }

        @Test func readsTheThreeArguments() {
            let scenario = LaunchScenario(
                defaults: defaults([
                    LaunchScenario.resetKey: true, LaunchScenario.networkKey: "offline",
                    LaunchScenario.speedKey: "fast",
                ]))
            #expect(scenario.reset)
            #expect(scenario.network == .offline)
            #expect(scenario.speed == .fast)
        }

        @Test func unknownValuesAreIgnored() {
            let scenario = LaunchScenario(
                defaults: defaults([
                    LaunchScenario.networkKey: "airplane", LaunchScenario.speedKey: "warp",
                ]))
            #expect(scenario.network == nil)
            #expect(scenario.speed == nil)
            #expect(!scenario.reset)
        }

        @Test func nothingSetKeepsTheDefaults() {
            let scenario = LaunchScenario(defaults: defaults([:]))
            #expect(scenario == LaunchScenario(defaults: defaults([:])))
            #expect(!scenario.reset)
            #expect(scenario.network == nil)
            #expect(scenario.speed == nil)
        }

        @Test func resetRemovesTheFoldersAndTheChosenCar() throws {
            let folder = URL.temporaryDirectory.appending(path: UUID().uuidString)
            try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
            try Data("{}".utf8).write(to: folder.appending(path: "charging-state.json"))
            let suite = "LaunchScenarioTests.selection.\(UUID().uuidString)"
            let selection = GarageSelectionStore(suiteName: suite)
            selection.selectedID = VehicleID("macan-4-electric")
            let store = defaults([
                LaunchScenario.resetKey: true,
                LaunchScenario.developerURLKey: "taycancompanion://map",
            ])
            LaunchScenario(defaults: store).clear(
                folders: [folder], selection: selection, defaults: store)
            #expect(!FileManager.default.fileExists(atPath: folder.path()))
            #expect(selection.selectedID == nil)
            #expect(store.string(forKey: LaunchScenario.developerURLKey) == nil)
        }

        @Test func withoutResetNothingIsRemoved() throws {
            let folder = URL.temporaryDirectory.appending(path: UUID().uuidString)
            try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
            let store = defaults([:])
            LaunchScenario(defaults: store).clear(
                folders: [folder], selection: GarageSelectionStore(suiteName: UUID().uuidString),
                defaults: store)
            #expect(FileManager.default.fileExists(atPath: folder.path()))
            try? FileManager.default.removeItem(at: folder)
        }
    }
#endif
