import Foundation

public struct ChargeLimit: Hashable, Sendable, Codable, Comparable {
    public static let minimum = 50
    public static let maximum = 100
    public static let step = 5
    public static let `default` = ChargeLimit(percent: 80)

    public let percent: Int

    public init(percent: Int) {
        let clamped = min(max(percent, Self.minimum), Self.maximum)
        self.percent = Int((Double(clamped) / Double(Self.step)).rounded()) * Self.step
    }

    public static func isValid(_ percent: Int) -> Bool {
        (minimum...maximum).contains(percent) && percent.isMultiple(of: step)
    }

    public static func < (lhs: ChargeLimit, rhs: ChargeLimit) -> Bool {
        lhs.percent < rhs.percent
    }
}
