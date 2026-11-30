import Foundation
import TaycanCompanionDomain
import Testing

struct DepartureScheduleTests {
    let calendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Europe/Madrid") ?? .gmt
        return calendar
    }()

    func date(_ day: Int, _ hour: Int, _ minute: Int) -> Date {
        calendar.date(
            from: DateComponents(year: 2026, month: 11, day: day, hour: hour, minute: minute))
            ?? .distantPast
    }

    @Test func departureLaterTodayIsToday() {
        let schedule = DepartureSchedule(hour: 7, minute: 30, isEnabled: true)
        #expect(
            schedule.nextDeparture(after: date(29, 6, 0), calendar: calendar) == date(29, 7, 30))
    }

    @Test func departureAlreadyPassedIsTomorrow() {
        let schedule = DepartureSchedule(hour: 7, minute: 30, isEnabled: true)
        #expect(
            schedule.nextDeparture(after: date(29, 22, 0), calendar: calendar) == date(30, 7, 30))
    }

    @Test func departureOnTheTurnOfTheMonthMovesToTheNextMonth() {
        let schedule = DepartureSchedule(hour: 3, minute: 0, isEnabled: true)
        let lastDay = date(30, 23, 0)
        let expected = calendar.date(
            from: DateComponents(year: 2026, month: 12, day: 1, hour: 3, minute: 0))
        #expect(schedule.nextDeparture(after: lastDay, calendar: calendar) == expected)
    }

    @Test func hoursAndMinutesAreClamped() {
        let schedule = DepartureSchedule(hour: 25, minute: -3, isEnabled: false)
        #expect(schedule.hour == 23)
        #expect(schedule.minute == 0)
    }

    @Test func disabledScheduleIsNotActive() {
        let settings = ChargingSettings(
            departure: DepartureSchedule(hour: 7, minute: 30, isEnabled: false))
        #expect(settings.activeDeparture == nil)
    }
}
