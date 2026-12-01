import FeatureMap
import Foundation
import TaycanCompanionDomain
import Testing

@MainActor
struct MapModelTests {
    @Test func listsChargersNearestFirst() async {
        let model = makeMapModel()
        await model.load()
        #expect(model.phase == .ready)
        #expect(
            model.rows.prefix(3).map(\.name) == [
                "Port Vell Parking", "Glòries Fast Hub", "Sants Station",
            ])
    }

    @Test func fastFilterShowsOnlyDCAndCounts() async {
        let model = makeMapModel()
        await model.load()
        model.filter = .fastDC
        #expect(model.rows.first?.name == "Glòries Fast Hub")
        #expect(model.rows.allSatisfy { $0.isFast })
        #expect(model.listFooter.hasPrefix("Chargers: 6 of 9"))
    }

    @Test func emptyFastFilterExplainsAndOffersAll() async {
        let onlyAC = MapFixtures.chargers().filter { $0.kind == .ac }
        let model = makeMapModel(StubChargerRepository(.success(MapFixtures.map(chargers: onlyAC))))
        await model.load()
        model.filter = .fastDC
        #expect(model.rows.isEmpty)
        #expect(model.listFooter == "No fast chargers nearby. Choose All to see every charger.")
        model.showAll()
        #expect(model.rows.count == onlyAC.count)
    }

    @Test func errorWithoutAListShowsTheBanner() async {
        let repository = StubChargerRepository(.failure(.server(statusCode: 500)))
        let model = makeMapModel(repository)
        await model.load()
        #expect(model.banner == "Couldn't load chargers")
        #expect(model.showsTryAgain)
        await repository.set(.success(MapFixtures.map()))
        await model.refresh()
        #expect(model.banner == nil)
    }

    @Test func errorWithAListKeepsIt() async {
        let repository = StubChargerRepository()
        let model = makeMapModel(repository)
        await model.load()
        await repository.set(.failure(.server(statusCode: 500)))
        await model.refresh()
        #expect(model.rows.count == 9)
        #expect(model.listFooter == "Couldn't update chargers. Showing the last list.")
    }

    @Test func offlineOpensTheListWithTheCacheTime() async {
        let repository = StubChargerRepository(
            .success(MapFixtures.map(isFromCache: true, readAt: MapFixtures.earlier)))
        let model = makeMapModel(repository)
        await model.load()
        #expect(model.layout == .list)
        #expect(model.banner == "The map needs a connection. Showing the list.")
        #expect(spaced(model.listFooter) == "Offline. Showing chargers from 9:42 AM")
    }

    @Test func offlineWithoutCacheFails() async {
        let model = makeMapModel(StubChargerRepository(.failure(.offline)))
        await model.load()
        #expect(model.phase == .failed(.offline))
        #expect(model.banner == "Couldn't load chargers")
    }

    @Test func switchingCarsReadsItsStatus() async {
        let model = makeMapModel()
        await model.load()
        model.select(MapFixtures.macanID)
        #expect(model.status == nil)
        await model.load()
        #expect(model.status?.status.vehicleID == MapFixtures.macanID)
    }

    @Test func reachOpensTheDestinations() async {
        let model = makeMapModel()
        await model.load()
        model.choose(DestinationID("sitges"))
        model.openReach()
        #expect(model.isChoosingDestination)
        #expect(model.destinationID == nil)
        #expect(model.destinationRows.first?.title == "Sitges · 42 km")
        #expect(model.destinationRows.last?.title == "Lisbon · 1,250 km")
    }
}
