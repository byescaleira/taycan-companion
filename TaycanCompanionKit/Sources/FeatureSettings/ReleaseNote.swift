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
                symbol: "bolt.car", color: .conceptSuccess,
                title: String(appLocalized: "Charging"),
                detail: String(
                    appLocalized: "Start, stop and schedule charging, with a Live Activity.")),
            ReleaseNote(
                symbol: "road.lanes", color: .conceptPrimary,
                title: String(appLocalized: "Trips"),
                detail: String(appLocalized: "Recent drives with their consumption and a chart.")),
            ReleaseNote(
                symbol: "map", color: .conceptWarning,
                title: String(appLocalized: "Chargers Map"),
                detail: String(appLocalized: "Sample chargers near the car and a reach check.")),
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
