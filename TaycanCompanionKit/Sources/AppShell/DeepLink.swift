import FeatureCore
import Foundation

enum DeepLink: Equatable {
    case section(AppSection)

    init(url: URL) {
        guard url.scheme == "taycancompanion" else {
            self = .section(.vehicle)
            return
        }
        switch url.host() {
        case "settings": self = .section(.settings)
        case "charging": self = .section(.charging)
        default: self = .section(.vehicle)
        }
    }

    static func handles(_ url: URL) -> Bool {
        url.scheme == "taycancompanion"
    }
}
