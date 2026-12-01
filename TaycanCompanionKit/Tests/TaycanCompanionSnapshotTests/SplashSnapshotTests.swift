import AppShell
import FeatureCore
import SwiftUI
import Testing

@MainActor
@Suite(.enabled(if: SnapshotDevice.shouldRun, Comment(rawValue: SnapshotDevice.reason)))
struct SplashSnapshotTests {
    @Test func splashLit() {
        let scene = SnapshotScene()
        assertScreen(
            SplashScreen(progress: 0.5, status: "Loading your content")
                .environment(scene.settingsModel()),
            in: scene, variants: [.light, .dark], isSheet: true)
    }
}
