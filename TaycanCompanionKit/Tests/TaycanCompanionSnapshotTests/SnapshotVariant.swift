import SnapshotTesting
import SwiftUI
import UIKit

struct SnapshotVariant: Sendable {
    let name: String
    let size: CGSize
    let style: UIUserInterfaceStyle
    let category: UIContentSizeCategory
    let idiom: UIUserInterfaceIdiom

    static let light = SnapshotVariant(
        name: "light", size: phone, style: .light, category: .large, idiom: .phone)
    static let dark = SnapshotVariant(
        name: "dark", size: phone, style: .dark, category: .large, idiom: .phone)
    static let ax3 = SnapshotVariant(
        name: "ax3", size: phone, style: .light, category: .accessibilityExtraLarge, idiom: .phone)
    static let iPadLight = SnapshotVariant(
        name: "ipad-light", size: pad, style: .light, category: .large, idiom: .pad)

    static let content: [SnapshotVariant] = [.light, .dark, .ax3]

    private static let phone = CGSize(width: 402, height: 874)
    private static let pad = CGSize(width: 1032, height: 1376)

    var dynamicTypeSize: DynamicTypeSize {
        category == .accessibilityExtraLarge ? .accessibility3 : .large
    }

    var colorScheme: ColorScheme { style == .dark ? .dark : .light }

    @MainActor var config: ViewImageConfig {
        let isPad = idiom == .pad
        let traits = UITraitCollection { traits in
            traits.displayScale = 2
            traits.userInterfaceStyle = style
            traits.preferredContentSizeCategory = category
            traits.userInterfaceIdiom = idiom
            traits.horizontalSizeClass = isPad ? .regular : .compact
            traits.verticalSizeClass = .regular
        }
        let safeArea =
            isPad
            ? UIEdgeInsets(top: 24, left: 0, bottom: 20, right: 0)
            : UIEdgeInsets(top: 62, left: 0, bottom: 34, right: 0)
        return ViewImageConfig(safeArea: safeArea, size: size, traits: traits)
    }
}
