import SwiftUI
import TaycanCompanionDesignSystem
import Testing
import UIKit

@MainActor
struct ConceptColorTests {
    @Test(arguments: [
        (false, false, 0x0E0F12), (true, false, 0xF7F8FA), (false, true, 0x000000),
        (true, true, 0xFFFFFF),
    ])
    func primaryFollowsAppearanceAndIncreasedContrast(dark: Bool, high: Bool, expected: Int) {
        #expect(hex(Color.conceptPrimary, dark: dark, high: high) == expected)
    }

    @Test func semanticColorsUseTheConceptRoles() {
        #expect(hex(Color.positive, dark: false, high: false) == 0x137A36)
        #expect(hex(Color.negative, dark: true, high: false) == 0xFF6B7D)
        #expect(hex(Color.warning, dark: false, high: true) == 0x6B3F00)
        #expect(hex(Color.info, dark: true, high: false) == 0x74AEFF)
    }

    @Test(arguments: [
        Color.conceptPrimary, .conceptContrastMedium, .conceptContrastHigh, .conceptSuccess,
        .conceptWarning, .conceptError, .conceptInfo,
    ])
    func textTokensPassAAOnBackgroundAndSurface(color: Color) {
        for dark in [false, true] {
            let text = hex(color, dark: dark, high: false)
            for background in [Color.conceptBackground, .conceptSurface] {
                let ratio = contrast(text, hex(background, dark: dark, high: false))
                #expect(ratio >= 4.5, "contrast \(ratio) in \(dark ? "dark" : "light")")
            }
        }
    }

    @Test(arguments: [Color.conceptSuccess, .conceptWarning, .conceptError, .conceptInfo])
    func chipTextPassesAAOnItsOwnTint(color: Color) {
        let rows: [(dark: Bool, background: Color)] = [
            (false, .conceptBackground), (true, .conceptBackground), (true, .conceptSurface),
        ]
        for (dark, background) in rows {
            let text = hex(color, dark: dark, high: false)
            let base = hex(background, dark: dark, high: false)
            let ratio = contrast(text, blend(text, over: base, alpha: Chip.backgroundOpacity))
            #expect(ratio >= 4.5, "chip contrast \(ratio) in \(dark ? "dark" : "light")")
        }
    }

    @Test(arguments: [(0x5B8FB9, 0x8DB8DA), (0x5E8C1F, 0xA6D85A)])
    func paintSegmentsReachThreeToOneOnThePlate(light: Int, dark: Int) {
        let paint = Color(paint: UInt32(light), dark: UInt32(dark))
        let plates: [(dark: Bool, background: Color)] = [
            (false, .conceptBackground), (true, .conceptSurface),
        ]
        for (isDark, plate) in plates {
            let ratio = contrast(
                hex(paint, dark: isDark, high: false), hex(plate, dark: isDark, high: false))
            #expect(ratio >= 3, "paint contrast \(ratio) in \(isDark ? "dark" : "light")")
        }
    }

    private func blend(_ top: Int, over bottom: Int, alpha: Double) -> Int {
        let channel = { (shift: Int) -> Int in
            let upper = Double((top >> shift) & 0xFF)
            let lower = Double((bottom >> shift) & 0xFF)
            return Int((upper * alpha + lower * (1 - alpha)).rounded())
        }
        return channel(16) << 16 | channel(8) << 8 | channel(0)
    }

    private func hex(_ color: Color, dark: Bool, high: Bool) -> Int {
        let traits = UITraitCollection {
            $0.userInterfaceStyle = dark ? .dark : .light
            $0.accessibilityContrast = high ? .high : .normal
        }
        var red: CGFloat = 0
        var green: CGFloat = 0
        var blue: CGFloat = 0
        var alpha: CGFloat = 0
        UIColor(color).resolvedColor(with: traits).getRed(
            &red, green: &green, blue: &blue, alpha: &alpha)
        let value = { (channel: CGFloat) in Int((channel * 255).rounded()) }
        return value(red) << 16 | value(green) << 8 | value(blue)
    }

    private func contrast(_ first: Int, _ second: Int) -> Double {
        let lighter = max(luminance(first), luminance(second))
        let darker = min(luminance(first), luminance(second))
        return (lighter + 0.05) / (darker + 0.05)
    }

    private func luminance(_ rgb: Int) -> Double {
        let linear = { (channel: Int) -> Double in
            let value = Double(channel) / 255
            return value <= 0.039_28 ? value / 12.92 : pow((value + 0.055) / 1.055, 2.4)
        }
        return 0.2126 * linear((rgb >> 16) & 255) + 0.7152 * linear((rgb >> 8) & 255) + 0.0722
            * linear(rgb & 255)
    }
}
