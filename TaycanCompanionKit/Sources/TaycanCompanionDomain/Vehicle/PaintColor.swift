import Foundation

public struct PaintColor: Hashable, Sendable {
    public static let neutral = PaintColor(name: "", light: 0x0E0F12, dark: 0xF7F8FA)

    public let name: String
    public let light: UInt32
    public let dark: UInt32

    public init(name: String, light: UInt32, dark: UInt32) {
        self.name = name
        self.light = light
        self.dark = dark
    }

    public var isNeutral: Bool { self == .neutral }

    public static func hex(_ text: String) -> UInt32? {
        let digits = text.hasPrefix("#") ? String(text.dropFirst()) : text
        guard digits.count == 6, let value = UInt32(digits, radix: 16) else { return nil }
        return value
    }
}
