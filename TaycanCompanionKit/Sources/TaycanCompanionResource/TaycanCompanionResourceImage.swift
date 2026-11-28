import SwiftUI

public enum TaycanCompanionResourceImage {
    public static func appIcon(_ name: String) -> Image {
        Image(name, bundle: .module)
    }
}
