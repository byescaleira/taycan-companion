import AppShell
import FeatureCore
import FeatureSettings
import SwiftUI

@main
struct TaycanCompanionApp: App {
    @State private var settings: SettingsModel
    @State private var flags = FeatureFlags()

    init() {
        TaycanCompanionAppearance.install()
        let settings = SettingsModel()
        settings.onNetworkChange = { TaycanCompanionServices.shared.setNetwork($0.rawValue) }
        settings.onSpeedChange = { TaycanCompanionServices.shared.setSpeed($0.rawValue) }
        settings.onChargerChange = { charger, id in
            TaycanCompanionServices.shared.setCharger(charger.rawValue, for: id)
        }
        _settings = State(initialValue: settings)
    }

    var body: some Scene {
        WindowGroup {
            TaycanCompanionRootView()
                .featureFlags(flags)
                .taycanCompanionSettings(settings)
                .task { await loadDemo() }
        }
    }
}

extension TaycanCompanionApp {
    @MainActor private func loadDemo() async {
        let services = TaycanCompanionServices.shared
        let state = await services.demoState()
        settings.loadDemo(
            speed: DemoSpeed(rawValue: state.speed) ?? .realTime,
            vehicles: state.vehicles.map {
                DemoVehicle(
                    id: $0.id, name: $0.name,
                    charger: DemoCharger(rawValue: $0.charger) ?? .unplugged)
            })
        await services.reconcileActivities()
    }
}

private struct TaycanCompanionRootView: View {
    @State private var window = TaycanCompanionWindow(
        vehicles: TaycanCompanionServices.shared.vehicles,
        charging: TaycanCompanionServices.shared.charging,
        trips: TaycanCompanionServices.shared.trips,
        chargers: TaycanCompanionServices.shared.chargers)
    @State private var launch = LaunchProgress()

    var body: some View {
        MainScreen()
            .taycanCompanionWindow(window)
            .environment(launch)
            .task { launch.finish(.database) }
    }
}
