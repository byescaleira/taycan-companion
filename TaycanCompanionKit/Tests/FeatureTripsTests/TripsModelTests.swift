import FeatureCore
import FeatureTrips
import Foundation
import TaycanCompanionDomain
import Testing

@MainActor
struct TripsModelTests {
    @Test func loadsTheTaycanTripsNewestFirst() async {
        let model = makeTripsModel()
        await model.load()
        #expect(model.phase == .ready)
        #expect(model.trips.count == 8)
        #expect(model.display()?.rows.first?.title == "Home → Office")
    }

    @Test func emptyListShowsNoRows() async {
        let repository = StubTripRepository(results: [
            TripsFixtures.taycanID: .success(TripsFixtures.reading([]))
        ])
        let model = makeTripsModel(repository)
        await model.load()
        #expect(model.display()?.rows.isEmpty == true)
    }

    @Test func errorWithoutAListFailsTheScreen() async {
        let repository = StubTripRepository(results: [
            TripsFixtures.taycanID: .failure(.server(statusCode: 500))
        ])
        let model = makeTripsModel(repository)
        await model.load()
        #expect(model.phase == .failed(.server(statusCode: 500)))
        await repository.set(
            .success(TripsFixtures.reading(TripsFixtures.taycanTrips)), for: TripsFixtures.taycanID)
        await model.refresh()
        #expect(model.phase == .ready)
    }

    @Test func errorWithAListKeepsItAndExplains() async {
        let repository = StubTripRepository()
        let model = makeTripsModel(repository)
        await model.load()
        await repository.set(.failure(.server(statusCode: 500)), for: TripsFixtures.taycanID)
        await model.refresh()
        #expect(model.trips.count == 8)
        #expect(model.footer == "Couldn't update trips. Showing the last list.")
    }

    @Test func offlineShowsTheCachedListWithItsTime() async {
        let readAt = TripsFixtures.date(30, 9, 42)
        let repository = StubTripRepository(results: [
            TripsFixtures.taycanID: .success(
                TripsFixtures.reading(TripsFixtures.taycanTrips, isFromCache: true, readAt: readAt))
        ])
        let model = makeTripsModel(repository)
        await model.load()
        #expect(spaced(model.footer) == "Offline. Showing trips from 9:42 AM")
        let trip = TripsFixtures.taycanTrips[0]
        #expect(model.route(for: trip) == .trip(trip, cachedAt: readAt))
    }

    @Test func offlineWithoutCacheFailsTheScreen() async {
        let repository = StubTripRepository(results: [TripsFixtures.taycanID: .failure(.offline)])
        let model = makeTripsModel(repository)
        await model.load()
        #expect(model.phase == .failed(.offline))
    }

    @Test func switchingCarsDropsTheOldReading() async {
        let repository = StubTripRepository()
        let model = makeTripsModel(repository)
        await model.load()
        model.select(TripsFixtures.macanID)
        #expect(model.reading == nil)
        #expect(model.phase == .loading)
        await model.load()
        #expect(model.trips.count == 6)
        #expect(model.trips.allSatisfy { $0.vehicleID == TripsFixtures.macanID })
    }

    @Test func readingForAnotherCarIsIgnored() async {
        let repository = StubTripRepository(results: [
            TripsFixtures.taycanID: .success(TripsFixtures.reading(TripsFixtures.macanTrips))
        ])
        let model = makeTripsModel(repository)
        await model.load()
        #expect(model.reading == nil)
    }
}
