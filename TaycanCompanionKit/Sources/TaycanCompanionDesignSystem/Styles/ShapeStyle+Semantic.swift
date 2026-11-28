import SwiftUI

extension ShapeStyle where Self == Color {
    public static var positive: Color { .conceptSuccess }
    public static var negative: Color { .conceptError }
    public static var warning: Color { .conceptWarning }
    public static var info: Color { .conceptInfo }
    public static var companion: Color { .conceptContrastMedium }
    public static var disabled: Color { .gray }
    public static var subtleFill: Color { Color.secondary.opacity(.opacityFill) }
    public static var rowFill: Color { Color.secondary.opacity(0.08) }
}
