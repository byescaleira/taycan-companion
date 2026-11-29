import Foundation

public struct ChargingEstimate: Hashable, Sendable {
    public static let departureBuffer = Duration.seconds(15 * 60)

    public let timeToLimit: Duration
    public let endsAt: Date
    public let departure: Date?
    public let startsAt: Date?
    public let expectedPercentAtDeparture: Int?

    public init(
        timeToLimit: Duration, endsAt: Date, departure: Date? = nil, startsAt: Date? = nil,
        expectedPercentAtDeparture: Int? = nil
    ) {
        self.timeToLimit = timeToLimit
        self.endsAt = endsAt
        self.departure = departure
        self.startsAt = startsAt
        self.expectedPercentAtDeparture = expectedPercentAtDeparture
    }

    public var reachesLimitByDeparture: Bool { expectedPercentAtDeparture == nil }

    public static func make(
        percent: Int, limit: ChargeLimit, charger: ChargerKind?, departure: DepartureSchedule?,
        spec: VehicleSpec, now: Date, calendar: Calendar, speed: ChargingSpeed = .realTime
    ) -> ChargingEstimate? {
        guard let charger,
            let timeToLimit = ChargingCurve.duration(
                from: Double(percent), to: Double(limit.percent), charger: charger, spec: spec,
                speed: speed)
        else { return nil }
        let endsAt = now.addingTimeInterval(timeToLimit.seconds)
        guard let departure, departure.isEnabled else {
            return ChargingEstimate(timeToLimit: timeToLimit, endsAt: endsAt)
        }
        let leaving = departure.nextDeparture(after: now, calendar: calendar)
        let latestStart = leaving.addingTimeInterval(
            -timeToLimit.seconds - departureBuffer.seconds)
        let startsAt = floorToMinute(max(latestStart, now), calendar: calendar)
        let available = Duration.seconds(max(leaving.timeIntervalSince(now), 0))
        let reachable = ChargingCurve.percent(
            after: available, from: Double(percent), limit: limit, charger: charger, spec: spec,
            speed: speed)
        let expected = Int(reachable.rounded(.down))
        return ChargingEstimate(
            timeToLimit: timeToLimit, endsAt: endsAt, departure: leaving, startsAt: startsAt,
            expectedPercentAtDeparture: expected < limit.percent ? expected : nil)
    }

    static func floorToMinute(_ date: Date, calendar: Calendar) -> Date {
        calendar.dateInterval(of: .minute, for: date)?.start ?? date
    }
}

extension Date {
    public func roundedUpToMinute(calendar: Calendar = .current) -> Date {
        guard let start = calendar.dateInterval(of: .minute, for: self)?.start, start < self else {
            return self
        }
        return start.addingTimeInterval(60)
    }
}
