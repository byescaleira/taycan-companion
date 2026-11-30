#if DEBUG
    import Foundation
    import TaycanCompanionData
    import TaycanCompanionDomain
    import TaycanCompanionMock

    struct LaunchScenario: Equatable {
        static let resetKey = "taycancompanion.test.reset"
        static let networkKey = "taycancompanion.test.network"
        static let speedKey = "taycancompanion.test.speed"
        static let developerURLKey = "taycancompanion.developer.openURL"

        let reset: Bool
        let network: NetworkScenario?
        let speed: ChargingSpeed?

        init(defaults: UserDefaults) {
            reset = defaults.bool(forKey: Self.resetKey)
            network = defaults.string(forKey: Self.networkKey).flatMap(NetworkScenario.init)
            speed = defaults.string(forKey: Self.speedKey).flatMap(ChargingSpeed.init)
        }

        func clear(folders: [URL], selection: GarageSelectionStore, defaults: UserDefaults) {
            guard reset else { return }
            for folder in folders {
                try? FileManager.default.removeItem(at: folder)
            }
            selection.selectedID = nil
            defaults.removeObject(forKey: Self.developerURLKey)
        }
    }
#endif
