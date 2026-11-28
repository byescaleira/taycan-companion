import SwiftUI

#if canImport(UIKit)
    import UIKit
#elseif canImport(AppKit)
    import AppKit
#endif

extension Color {
    public static let conceptPrimary = Color(
        light: 0x0E0F12, dark: 0xF7F8FA, lightHighContrast: 0x000000, darkHighContrast: 0xFFFFFF)
    public static let conceptBackground = Color(light: 0xFFFFFF, dark: 0x0B0C0E)
    public static let conceptSurface = Color(light: 0xEEF0F3, dark: 0x1C1E22)
    public static let conceptContrastLow = Color(light: 0xD5D8DD, dark: 0x3A3D43)
    public static let conceptContrastMedium = Color(
        light: 0x62666E, dark: 0x9A9EA6, lightHighContrast: 0x45484E, darkHighContrast: 0xBCC0C7)
    public static let conceptContrastHigh = Color(
        light: 0x2F3237, dark: 0xD9DCE1, lightHighContrast: 0x1B1D21, darkHighContrast: 0xEDEFF2)
    public static let conceptSuccess = Color(
        light: 0x137A36, dark: 0x3FCB6B, lightHighContrast: 0x0C5A27, darkHighContrast: 0x6FE08F)
    public static let conceptWarning = Color(
        light: 0x8F5400, dark: 0xF2A73B, lightHighContrast: 0x6B3F00, darkHighContrast: 0xFFC56F)
    public static let conceptError = Color(
        light: 0xC0112D, dark: 0xFF6B7D, lightHighContrast: 0x920A20, darkHighContrast: 0xFF9AA6)
    public static let conceptInfo = Color(
        light: 0x1D5CB8, dark: 0x74AEFF, lightHighContrast: 0x14438A, darkHighContrast: 0xA2C8FF)

    init(light: UInt32, dark: UInt32) {
        self.init(light: light, dark: dark, lightHighContrast: light, darkHighContrast: dark)
    }

    init(light: UInt32, dark: UInt32, lightHighContrast: UInt32, darkHighContrast: UInt32) {
        #if canImport(UIKit)
            self.init(
                uiColor: UIColor {
                    let high = $0.accessibilityContrast == .high
                    let value =
                        $0.userInterfaceStyle == .dark
                        ? (high ? darkHighContrast : dark) : (high ? lightHighContrast : light)
                    return UIColor(rgb: value)
                })
        #elseif canImport(AppKit)
            self.init(
                nsColor: NSColor(name: nil) {
                    switch $0.bestMatch(from: [
                        .accessibilityHighContrastDarkAqua, .accessibilityHighContrastAqua,
                        .darkAqua, .aqua,
                    ]) {
                    case .darkAqua: NSColor(rgb: dark)
                    case .accessibilityHighContrastAqua: NSColor(rgb: lightHighContrast)
                    case .accessibilityHighContrastDarkAqua: NSColor(rgb: darkHighContrast)
                    default: NSColor(rgb: light)
                    }
                })
        #else
            self.init(rgb: light)
        #endif
    }
}

#if canImport(UIKit)
    extension UIColor {
        convenience init(rgb: UInt32) {
            self.init(
                red: CGFloat((rgb >> 16) & 255) / 255, green: CGFloat((rgb >> 8) & 255) / 255,
                blue: CGFloat(rgb & 255) / 255, alpha: 1)
        }
    }
#elseif canImport(AppKit)
    extension NSColor {
        convenience init(rgb: UInt32) {
            self.init(
                srgbRed: CGFloat((rgb >> 16) & 255) / 255, green: CGFloat((rgb >> 8) & 255) / 255,
                blue: CGFloat(rgb & 255) / 255, alpha: 1)
        }
    }
#endif
