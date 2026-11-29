import Foundation

public struct DepartureSchedule: Hashable, Sendable, Codable {
    public static let `default` = DepartureSchedule(hour: 7, minute: 30, isEnabled: true)

    public let hour: Int
    public let minute: Int
    public let isEnabled: Bool

    public init(hour: Int, minute: Int, isEnabled: Bool) {
        self.hour = min(max(hour, 0), 23)
        self.minute = min(max(minute, 0), 59)
        self.isEnabled = isEnabled
    }

    public func nextDeparture(after date: Date, calendar: Calendar) -> Date {
        let components = DateComponents(hour: hour, minute: minute, second: 0)
        return calendar.nextDate(
            after: date, matching: components, matchingPolicy: .nextTime,
            direction: .forward) ?? date
    }
}
