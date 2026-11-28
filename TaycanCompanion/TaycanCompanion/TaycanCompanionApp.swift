import AppIntents
import AppShell
import FeatureCore
import FeatureSettings
import Observation
import SwiftUI
import TaycanCompanionData

@main
struct TaycanCompanionApp: App {
    @State private var settings: SettingsModel
    @State private var bootstrap: TaycanCompanionBootstrap

    init() {
        TaycanCompanionAppearance.install()
        let settings = SettingsModel()
        _settings = State(initialValue: settings)
        _bootstrap = State(initialValue: TaycanCompanionBootstrap())
        NewItemIntent.open = { TaycanCompanionServices.shared.pendingURL = $0 }
    }

    var body: some Scene {
        WindowGroup {
            TaycanCompanionRootView()
                .environment(bootstrap)
                .featureFlags(bootstrap.flags)
                .taycanCompanionSettings(settings)
        }
    }
}

@MainActor @Observable
private final class TaycanCompanionBootstrap {
    private(set) var database: TaycanCompanionDatabase?
    private(set) var error: String?
    let flags = FeatureFlags()

    func prepare() async {
        guard database == nil else { return }
        error = nil
        do {
            let database = try await TaycanCompanionServices.shared.database()
            self.database = database
            #if DEBUG
                if UserDefaults.standard.bool(forKey: "taycancompanion.developer.showcase") {
                    try? await ShowcaseData.seed(database.repositories)
                }
            #endif
        } catch {
            self.error = error.localizedDescription
        }
    }
}

private struct TaycanCompanionRootView: View {
    @Environment(TaycanCompanionBootstrap.self) private var bootstrap
    @State private var window: TaycanCompanionWindow?
    @State private var launch = LaunchProgress()
    @State private var attempt = 0

    var body: some View {
        Group {
            if let window {
                MainScreen().taycanCompanionWindow(window).environment(launch)
            } else if let error = bootstrap.error {
                ContentUnavailableView {
                    Label(
                        "Couldn't open TaycanCompanion",
                        systemImage: "externaldrive.badge.exclamationmark")
                } description: {
                    Text(error)
                } actions: {
                    Button("Try Again") { attempt += 1 }
                }
            } else {
                SplashScreen(progress: launch.fraction, status: launch.status)
            }
        }
        .task(id: attempt) {
            guard window == nil else { return }
            await bootstrap.prepare()
            guard !Task.isCancelled else { return }
            if let database = bootstrap.database {
                window = TaycanCompanionWindow(provider: database)
                launch.finish(.database)
            }
        }
    }
}

struct TaycanCompanionShortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(
            intent: NewItemIntent(),
            phrases: [
                "Add an item in \(.applicationName)",
                "Create an item in \(.applicationName)",
            ],
            shortTitle: "New Item", systemImageName: "plus.circle")
    }
}
