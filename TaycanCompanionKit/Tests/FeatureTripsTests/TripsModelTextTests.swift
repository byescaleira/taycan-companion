import FeatureTrips
import Foundation
import TaycanCompanionDomain
import Testing

@MainActor
struct TripsModelTextTests {
    @Test func taycanSummaryAndFirstRow() async throws {
        let model = makeTripsModel()
        await model.load()
        let display = try #require(model.display())
        #expect(display.average == "20.6 kWh/100 km")
        #expect(display.totals == "448 km · 8 trips")
        let first = try #require(display.rows.first)
        #expect(first.title == "Home → Office")
        #expect(spaced(first.date) == "Today, 8:10 AM")
        #expect(first.detail == "18.4 km · 21.2 kWh/100 km")
        #expect(spaced(display.rows[1].date) == "Yesterday, 6:05 PM")
    }

    @Test func voiceOverReadsTheSummaryAsOneSentence() async throws {
        let model = makeTripsModel()
        await model.load()
        let display = try #require(model.display())
        #expect(
            display.accessibilityLabel
                == "Average consumption, 20.6 kilowatt-hours per 100 kilometers. 448 kilometers in 8 trips, last 30 days."
        )
    }

    @Test func macanTripWithoutEnergyIsUnavailable() async throws {
        let model = makeTripsModel(saved: TripsFixtures.macanID)
        await model.load()
        let display = try #require(model.display())
        #expect(display.average == "19.5 kWh/100 km")
        #expect(display.totals == "98 km · 6 trips")
        #expect(display.rows.last?.detail == "15.3 km · Unavailable")
    }

    @Test func usEnglishUsesMiles() async throws {
        let model = makeTripsModel(locale: Locale(identifier: "en_US"))
        await model.load()
        let first = try #require(model.display()?.rows.first)
        #expect(first.detail == "11.4 mi · 34.1 kWh/100 mi")
    }

    @Test func germanUsesCommasAndTwentyFourHours() async throws {
        let model = makeTripsModel(locale: Locale(identifier: "de_DE"))
        await model.load()
        let display = try #require(model.display())
        #expect(display.average.hasPrefix("20,6"))
        #expect(display.rows.first?.detail.contains("18,4 km") == true)
        #expect(display.rows.first?.date.contains("8:10") == true)
        #expect(display.rows.first?.date.contains("AM") == false)
    }

    @Test func detailShowsEveryLine() {
        let detail = TripsModel.detail(
            TripsFixtures.taycanTrips[0], cachedAt: nil, locale: TripsFixtures.metric,
            calendar: TripsFixtures.calendar, now: TripsFixtures.now)
        #expect(detail.title == "Home → Office")
        #expect(detail.date.hasPrefix("Today, 8:10"))
        #expect(spaced(detail.date)?.hasSuffix("8:42 AM") == true)
        let values = Dictionary(uniqueKeysWithValues: detail.lines.map { ($0.id, $0.value) })
        #expect(values["distance"] == "18.4 km")
        #expect(values["duration"] == "32 min")
        #expect(values["energy"] == "3.9 kWh")
        #expect(values["consumption"] == "21.2 kWh/100 km")
        #expect(values["battery"] == "82% → 78%")
        #expect(detail.footer == nil)
    }

    @Test func detailWithoutEnergyAndFromTheCache() {
        let detail = TripsModel.detail(
            TripsFixtures.macanTrips[5], cachedAt: TripsFixtures.date(30, 9, 42),
            locale: TripsFixtures.metric, calendar: TripsFixtures.calendar, now: TripsFixtures.now)
        let values = Dictionary(uniqueKeysWithValues: detail.lines.map { ($0.id, $0.value) })
        #expect(values["energy"] == "Unavailable")
        #expect(values["consumption"] == "Unavailable")
        #expect(spaced(detail.footer) == "Offline. Showing trips from 9:42 AM")
    }
}
