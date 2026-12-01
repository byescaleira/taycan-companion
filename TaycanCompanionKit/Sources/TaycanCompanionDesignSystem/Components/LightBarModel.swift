import Foundation

public struct LightBarModel: Equatable, Sendable {
    public static let segments = 40
    public static let pulsePeriod: TimeInterval = 1.6

    public let count: Int
    public let lit: Int
    public let limitIndex: Int?

    public static func make(fraction: Double, limit: Double?, count: Int = segments)
        -> LightBarModel
    {
        let value = fraction.isNaN ? 0 : min(max(fraction, 0), 1)
        let lit = min(max(Int((value * Double(count)).rounded(.down)), 0), count)
        let limitIndex = limit.flatMap { limit -> Int? in
            guard !limit.isNaN, limit > 0 else { return nil }
            return min(max(Int((min(limit, 1) * Double(count)).rounded(.up)) - 1, 0), count - 1)
        }
        return LightBarModel(count: count, lit: lit, limitIndex: limitIndex)
    }

    public static func pulse(at time: TimeInterval, segment: Int, lit: Int) -> Double {
        guard lit > 0, segment < lit else { return 0 }
        let phase = time.truncatingRemainder(dividingBy: pulsePeriod) / pulsePeriod
        let crest = phase * Double(lit + 6) - 3
        let distance = abs(Double(segment) - crest)
        return max(0, 1 - distance / 3)
    }
}
