import SwiftUI
import UIKit

public enum TaycanCompanionResourceImage {
    public static let crest = "PorscheCrest"
    public static let wordmark = "PorscheWordmark"

    public static func appIcon(_ name: String) -> Image {
        Image(name, bundle: .module)
    }

    public static func brand(_ name: String) -> Image? {
        guard UIImage(named: name, in: .module, with: nil) != nil else { return nil }
        return Image(name, bundle: .module)
    }
}
