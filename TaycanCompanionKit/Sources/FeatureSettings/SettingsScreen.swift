import FeatureCore
import SwiftUI
import TaycanCompanionDesignSystem
import TaycanCompanionDomain

public struct SettingsScreen<Extra: View>: View {
    private let extra: Extra

    public init(@ViewBuilder extra: () -> Extra) {
        self.extra = extra()
    }

    public var body: some View {
        Group {
            #if os(macOS)
                Form { SettingsSections(extra: extra) }.formStyle(.grouped)
            #else
                AdaptiveList { SettingsSections(extra: extra) }
            #endif
        }
        .emphasisTitle("Settings")
    }
}

extension SettingsScreen where Extra == EmptyView {
    public init() {
        self.init { EmptyView() }
    }
}

private struct SettingsSections<Extra: View>: View {
    @Environment(SettingsModel.self) private var settings
    @Environment(\.showGuide) private var showGuide
    @Environment(\.featureFlags) private var flags
    let extra: Extra

    var body: some View {
        Section {
            SettingsRow(
                "Appearance", symbol: "paintbrush", color: .conceptPrimary,
                value: settings.appearance.title
            ) {
                AppearanceScreen()
            }
            SettingsRow(
                "Language", symbol: "globe", color: .conceptPrimary,
                value: settings.language.nativeName
            ) {
                SettingsPage("Language") { LanguageSection() }
            }
        } header: {
            Text("General")
        }
        DemoSection()
        extra
        Section {
            if showGuide != nil, flags?.isOn(.guides) != false {
                SettingsRow("Guides", symbol: "book", color: .conceptPrimary) {
                    GuidesHubScreen()
                }
            }
            SettingsRow(
                "About Taycan Companion Concept", symbol: "info.circle", color: .conceptPrimary,
                value: settings.info.version
            ) {
                AboutScreen()
            }
        } header: {
            Text("Help")
        }
        DevelopmentRow()
    }
}

private struct DevelopmentRow: View {
    @Environment(\.featureFlags) private var flags

    var body: some View {
        #if DEBUG
            if flags != nil {
                Section {
                    SettingsRow("Developer", symbol: "hammer", color: .conceptPrimary) {
                        SettingsPage("Developer") { FlagsSection() }
                    }
                }
            }
        #endif
    }
}
