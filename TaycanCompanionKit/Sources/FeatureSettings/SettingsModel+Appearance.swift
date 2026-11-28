import FeatureCore
import Foundation
import SwiftUI
import TaycanCompanionDesignSystem
import TaycanCompanionDomain

struct ThemeSample {
    struct Row: Identifiable {
        let symbol: String
        let title: String
        let color: Color
        let detail: String
        let fraction: Double

        var id: String { symbol }
    }

    let title: String
    let caption: String
    let headline: String
    let rows: [Row]
}

extension SettingsModel {
    var themeFooter: String {
        switch appearance {
        case .system:
            String(
                appLocalized:
                    "Taycan Companion Concept follows the light and dark setting of your device.")
        case .light, .dark:
            String(
                appLocalized: "Taycan Companion Concept keeps this look whatever your device uses.")
        }
    }

    var themeSample: ThemeSample {
        ThemeSample(
            title: String(appLocalized: "Vehicle"),
            caption: String(appLocalized: "Taycan 4S"),
            headline: 12.formatted(.number.locale(.app)),
            rows: [
                ThemeSample.Row(
                    symbol: "bolt", title: String(appLocalized: "Battery"),
                    color: .conceptWarning,
                    detail: String(appLocalized: "Today"), fraction: 0.64),
                ThemeSample.Row(
                    symbol: "road.lanes", title: String(appLocalized: "Range"),
                    color: .conceptInfo,
                    detail: String(appLocalized: "Yesterday"), fraction: 0.3),
            ])
    }

    var languageFooter: String {
        String(
            appLocalized:
                "Taycan Companion Concept changes language right away. System texts, such as the keyboard and date pickers, follow the next time the app opens."
        )
    }
}
