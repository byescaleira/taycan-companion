import SwiftUI
import UIKit

public enum TaycanCompanionResourceImage {
    public static let crest = "PorscheCrest"
    public static let wordmark = "PorscheWordmark"

    public static let taycanModel = "TaycanModel"
    public static var bundle: Bundle { .module }

    public static func hasModel(_ name: String) -> Bool {
        Bundle.module.url(forResource: name, withExtension: "usdz") != nil
            || Bundle.module.url(forResource: name, withExtension: "usdz", subdirectory: "Models")
                != nil
    }

    public static func appIcon(_ name: String) -> Image {
        Image(name, bundle: .module)
    }

    public static func brand(_ name: String) -> Image? {
        guard UIImage(named: name, in: .module, with: nil) != nil else { return nil }
        return Image(name, bundle: .module)
    }
}
