import FeatureCore
import SwiftUI
import Testing

@testable import FeatureSettings

@MainActor
@Suite(.enabled(if: SnapshotDevice.shouldRun, Comment(rawValue: SnapshotDevice.reason)))
struct SettingsSnapshotTests {
    @Test func settingsRoot() {
        let scene = SnapshotScene()
        assertScreen(SettingsScreen().environment(scene.settingsModel()), in: scene)
    }

    @Test func settingsAbout() {
        let scene = SnapshotScene()
        assertScreen(AboutScreen().environment(scene.settingsModel()), in: scene)
    }

    @Test func settingsWhatsNew() {
        let scene = SnapshotScene()
        assertScreen(WhatsNewScreen().environment(scene.settingsModel()), in: scene)
    }
}
