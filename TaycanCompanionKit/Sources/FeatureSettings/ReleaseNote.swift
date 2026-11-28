import FeatureCore
import SwiftUI
import TaycanCompanionDesignSystem
import TaycanCompanionDomain

struct ReleaseNote: Identifiable, Equatable {
    let symbol: String
    let color: Color
    let title: String
    let detail: String

    var id: String { symbol }
}

extension ReleaseNote {
    static var firstVersion: [ReleaseNote] {
        [
            ReleaseNote(
                symbol: "car.side", color: .conceptInfo,
                title: String(appLocalized: "Vehicle Status"),
                detail: String(
                    appLocalized:
                        "Battery, range and the state of a Taycan 4S or a Macan 4 Electric."
                )),
            ReleaseNote(
                symbol: "book", color: .conceptSuccess, title: String(appLocalized: "Guides"),
                detail: String(appLocalized: "Short guides for every part of the app.")),
            ReleaseNote(
                symbol: "globe", color: .conceptContrastHigh,
                title: String(appLocalized: "Ten Languages"),
                detail: String(appLocalized: "Change the app's language right in Settings.")),
        ]
    }
}
