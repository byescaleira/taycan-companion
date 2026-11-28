import Foundation

public struct StateOfCharge: Hashable, Sendable, Comparable {
    public static let lowThreshold = 20
    public let percent: Int

    public init(percent: Int) {
        self.percent = min(max(percent, 0), 100)
    }

    public var fraction: Double { Double(percent) / 100 }

    public var isLow: Bool { percent <= Self.lowThreshold }

    public static func < (lhs: StateOfCharge, rhs: StateOfCharge) -> Bool {
        lhs.percent < rhs.percent
    }
}
