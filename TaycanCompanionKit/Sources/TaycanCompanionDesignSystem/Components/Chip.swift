import SwiftUI

public struct Chip: View {
    public static let backgroundOpacity: Double = .opacityFill

    public enum Shape: Sendable {
        case capsule, tag
    }

    private let text: Text
    private let color: Color
    private let shape: Shape
    private let font: Font
    private let symbol: String?

    public init(
        _ key: LocalizedStringKey, color: Color, shape: Shape = .tag, font: Font = .chipLabel,
        symbol: String? = nil
    ) {
        self.init(text: Text(key), color: color, shape: shape, font: font, symbol: symbol)
    }

    @_disfavoredOverload
    public init<S: StringProtocol>(
        _ text: S, color: Color, shape: Shape = .tag, font: Font = .chipLabel,
        symbol: String? = nil
    ) {
        self.init(text: Text(text), color: color, shape: shape, font: font, symbol: symbol)
    }

    private init(text: Text, color: Color, shape: Shape, font: Font, symbol: String?) {
        self.text = text
        self.color = color
        self.shape = shape
        self.font = font
        self.symbol = symbol
    }

    public var body: some View {
        let label =
            HStack(spacing: .space2XS) {
                if let symbol {
                    Image(systemName: symbol).accessibilityHidden(true)
                }
                text
            }
            .font(font)
            .foregroundStyle(color)
            .lineLimit(1)
            .padding(.horizontal, .spaceM)
            .padding(.vertical, shape == .capsule ? .spaceS : .space2XS)
        switch shape {
        case .capsule: label.background(color.opacity(Self.backgroundOpacity), in: .capsule)
        case .tag:
            label.background(
                color.opacity(Self.backgroundOpacity), in: .rect(cornerRadius: .radiusS))
        }
    }
}
