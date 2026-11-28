import FeatureCore
import SwiftUI
import TaycanCompanionDesignSystem

struct AppearanceScreen: View {
    var body: some View {
        SettingsPage("Appearance") {
            ThemeSection()
            AccentColorSection()
        }
    }
}
