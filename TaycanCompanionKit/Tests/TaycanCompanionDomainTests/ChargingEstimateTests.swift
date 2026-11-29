import Foundation
import TaycanCompanionDomain
import Testing

struct ChargingEstimateTests {
    let calendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "America/New_York") ?? .gmt
        return calendar
    }()

    func date(_ day: Int, _ hour: Int, _ minute: Int) -> Date {
        calendar.date(
            from: DateComponents(year: 2026, month: 11, day: day, hour: hour, minute: minute))
            ?? .distantPast
    }

    @Test func taycanAtHomeEndsElevenMinutesLater() throws {
        let estimate = try #require(
            ChargingEstimate.make(
                percent: 78, limit: .default, charger: .homeAC, departure: nil,
                spec: SampleSpecs.taycan, now: date(29, 10, 0), calendar: calendar))
        #expect((estimate.timeToLimit.seconds / 60).rounded(.up) == 11)
        #expect(estimate.startsAt == nil)
        #expect(estimate.reachesLimitByDeparture)
    }

    @Test func scheduledChargeStartsAtOneFiftyThree() throws {
        let estimate = try #require(
            ChargingEstimate.make(
                percent: 18, limit: .default, charger: .homeAC,
                departure: DepartureSchedule(hour: 7, minute: 30, isEnabled: true),
                spec: SampleSpecs.macan, now: date(29, 22, 0), calendar: calendar))
        #expect(estimate.startsAt == date(30, 1, 53))
        #expect(estimate.departure == date(30, 7, 30))
        #expect(estimate.reachesLimitByDeparture)
    }

    @Test func earlyDepartureExpectsSeventyFivePercent() throws {
        let estimate = try #require(
            ChargingEstimate.make(
                percent: 18, limit: .default, charger: .homeAC,
                departure: DepartureSchedule(hour: 3, minute: 0, isEnabled: true),
                spec: SampleSpecs.macan, now: date(29, 22, 0), calendar: calendar))
        #expect(estimate.expectedPercentAtDeparture == 75)
        #expect(estimate.startsAt == date(29, 22, 0))
    }

    @Test func noChargerMeansNoEstimate() {
        #expect(
            ChargingEstimate.make(
                percent: 18, limit: .default, charger: nil, departure: nil,
                spec: SampleSpecs.macan, now: date(29, 22, 0), calendar: calendar) == nil)
    }

    @Test func unpluggedMeansNoEstimate() {
        #expect(
            ChargingEstimate.make(
                percent: 18, limit: .default, charger: .unplugged, departure: nil,
                spec: SampleSpecs.macan, now: date(29, 22, 0), calendar: calendar) == nil)
    }
}
