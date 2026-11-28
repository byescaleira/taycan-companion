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
        _settings = State(initialValue: settings)
    }

    var body: some Scene {
        WindowGroup {
            TaycanCompanionRootView()
                .featureFlags(flags)
                .taycanCompanionSettings(settings)
        }
    }
}

private struct TaycanCompanionRootView: View {
    @State private var window = TaycanCompanionWindow(
        vehicles: TaycanCompanionServices.shared.vehicles)
    @State private var launch = LaunchProgress()

    var body: some View {
        MainScreen()
            .taycanCompanionWindow(window)
            .environment(launch)
            .task { launch.finish(.database) }
    }
}
