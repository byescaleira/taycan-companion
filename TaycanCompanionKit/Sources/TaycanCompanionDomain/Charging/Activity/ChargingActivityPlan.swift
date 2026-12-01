import Foundation

public enum ChargingActivityPlan: Hashable, Sendable {
    case keep, start, update, end

    public static func next(
        current: ChargingActivitySnapshot?, reading: ChargingReading
    ) -> ChargingActivityPlan {
        let incoming = ChargingActivitySnapshot(reading: reading)
        guard let current else {
            return reading.session.phase == .charging ? .start : .keep
        }
        guard incoming.updatedAt >= current.updatedAt else { return .keep }
        switch reading.session.phase {
        case .completed, .interrupted, .idle, .scheduled: return .end
        case .charging: return incoming == current ? .keep : .update
        }
    }
}

public struct ChargingActivitySnapshot: Hashable, Sendable, Codable {
    public var percent: Int
    public var limitPercent: Int
    public var powerKW: Double?
    public var startedAt: Double
    public var endsAt: Double
    public var updatedAt: Double
    public var phase: ChargingPhase

    public init(
        percent: Int, limitPercent: Int, powerKW: Double?, startedAt: Double, endsAt: Double,
        updatedAt: Double, phase: ChargingPhase
    ) {
        self.percent = percent
        self.limitPercent = limitPercent
        self.powerKW = powerKW
        self.startedAt = startedAt
        self.endsAt = endsAt
        self.updatedAt = updatedAt
        self.phase = phase
    }

    public init(reading: ChargingReading) {
        let session = reading.session
        let read = session.readAt.timeIntervalSince1970
        self.init(
            percent: session.charge.percent, limitPercent: session.limit.percent,
            powerKW: session.powerKW,
            startedAt: session.startedAt?.timeIntervalSince1970 ?? read,
            endsAt: session.endsAt?.timeIntervalSince1970 ?? read, updatedAt: read,
            phase: session.phase)
    }

    public var startDate: Date { Date(timeIntervalSince1970: startedAt) }
    public var endDate: Date { Date(timeIntervalSince1970: endsAt) }
    public var updateDate: Date { Date(timeIntervalSince1970: updatedAt) }
}
