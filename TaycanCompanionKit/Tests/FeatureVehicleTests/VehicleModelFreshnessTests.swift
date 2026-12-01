import Foundation
import TaycanCompanionDomain
import Testing

@testable import FeatureVehicle

@MainActor
struct VehicleModelFreshnessTests {
    private func loaded(isFromCache: Bool = false) async -> VehicleModel {
        let reading = VehicleReading(status: VehicleFixtures.taycan(), isFromCache: isFromCache)
        let model = VehicleModel(
            repository: StubVehicleRepository(results: [VehicleFixtures.taycanID: .success(reading)]
            ),
            savedSelection: nil, remember: { _ in },
            locale: { Locale(identifier: "en_GB") })
        await model.load()
        return model
    }

    private func after(_ seconds: TimeInterval) -> Date {
        VehicleFixtures.readAt.addingTimeInterval(seconds)
    }

    @Test func aReadingOfNowIsUpdatedJustNow() async {
        let model = await loaded()
        #expect(model.freshness(at: after(20)) == .current)
        #expect(model.freshnessText(at: after(20)) == "Updated just now")
    }

    @Test func fiveMinutesIsStillCurrent() async {
        let model = await loaded()
        #expect(model.freshnessText(at: after(5 * 60)) == "Updated 5 min ago")
        #expect(!model.showsRefreshInHero(at: after(5 * 60)))
    }

    @Test func exactlyFifteenMinutesIsStillCurrent() async {
        let model = await loaded()
        #expect(model.freshness(at: after(15 * 60)) == .current)
        #expect(model.freshnessText(at: after(15 * 60)) == "Updated 15 min ago")
    }

    @Test func afterFifteenMinutesTheReadingIsStale() async {
        let model = await loaded()
        #expect(model.freshness(at: after(16 * 60)) == .stale)
        #expect(model.freshnessText(at: after(16 * 60)) == "Last reading 16 min ago")
        #expect(model.showsRefreshInHero(at: after(16 * 60)))
    }

    @Test func threeHoursIsShownInHours() async {
        let model = await loaded()
        #expect(model.freshnessText(at: after(3 * 3_600)) == "Last reading 3 h ago")
    }

    @Test func twoDaysIsShownInDays() async {
        let model = await loaded()
        #expect(model.freshnessText(at: after(2 * 86_400)) == "Last reading 2 d ago")
    }

    @Test func aCachedReadingIsOfflineWithItsTime() async {
        let model = await loaded(isFromCache: true)
        let time = VehicleFixtures.readAt.formatted(
            Date.FormatStyle(date: .omitted, time: .shortened, locale: Locale(identifier: "en_GB")))
        #expect(model.freshness(at: after(60)) == .offline)
        #expect(model.freshnessText(at: after(60)) == "Offline. Showing the reading from \(time)")
        #expect(!model.showsRefreshInHero(at: after(60)))
    }
}
