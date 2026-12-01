import FeatureMap
import Foundation
import TaycanCompanionDomain
import Testing

@MainActor
struct MapModelReachTests {
    func reach(
        _ destination: String, car: VehicleID = MapFixtures.taycanID,
        garage: StubMapGarage = StubMapGarage()
    )
        async -> ReachDisplay?
    {
        let model = makeMapModel(garage: garage, saved: car)
        await model.load()
        return model.reach(for: DestinationID(destination))
    }

    @Test func taycanReachesValencia() async throws {
        let display = try #require(await reach("valencia"))
        #expect(display.verdict == "Reachable")
        #expect(display.symbol == "checkmark.circle")
        #expect(display.tone == .success)
        #expect(display.detail == "17% on arrival · 350 km")
        #expect(
            display.footer
                == "Keeps a 10% reserve. Uses the car's estimated range, the same as on Vehicle.")
        #expect(display.cacheLabel == nil)
    }

    @Test func macanIsTightToMontserrat() async throws {
        let display = try #require(await reach("montserrat", car: MapFixtures.macanID))
        #expect(display.verdict == "Tight")
        #expect(display.symbol == "exclamationmark.triangle")
        #expect(display.tone == .warning)
        #expect(display.detail == "6% on arrival · 62 km")
    }

    @Test func taycanStopsAtZaragozaForMadrid() async throws {
        let display = try #require(await reach("madrid"))
        #expect(display.verdict == "Charging stop needed")
        #expect(display.detail == "10% on arrival · 620 km")
        let stop = try #require(display.stop)
        #expect(stop.title == "Zaragoza A-2 Fast · 305 km")
        #expect(stop.arrival == "Arrive with 25%")
        #expect(stop.charge.hasPrefix("Charge to 65% · "))
    }

    @Test func macanMustChargeBeforeGirona() async throws {
        let display = try #require(await reach("girona", car: MapFixtures.macanID))
        #expect(display.verdict == "Charge before you leave")
        #expect(display.detail == "No fast charger on the way is in reach with a 10% reserve.")
    }

    @Test func lisbonNeedsMoreThanOneStop() async throws {
        let display = try #require(await reach("lisbon"))
        #expect(display.verdict == "Needs more than one stop")
        #expect(display.detail == "This demo plans one charging stop.")
    }

    @Test func emptyRangeOffersTryAgain() async throws {
        let garage = StubMapGarage()
        await garage.set(
            .success(MapFixtures.status(MapFixtures.taycanID, percent: 0, range: 0)),
            for: MapFixtures.taycanID)
        let display = try #require(await reach("sitges", garage: garage))
        #expect(display.verdict == "Range unavailable")
        #expect(display.offersTryAgain)
    }

    @Test func cachedStatusIsLabelled() async throws {
        let garage = StubMapGarage()
        await garage.set(
            .success(
                MapFixtures.status(
                    MapFixtures.taycanID, percent: 78, range: 452, isFromCache: true,
                    readAt: MapFixtures.earlier)), for: MapFixtures.taycanID)
        let display = try #require(await reach("sitges", garage: garage))
        #expect(display.detail == "70% on arrival · 42 km")
        #expect(spaced(display.cacheLabel) == "Based on the reading from 9:42 AM")
    }

    @Test func reachPointsFrameTheCarStopAndDestination() async {
        let model = makeMapModel()
        await model.load()
        model.choose(DestinationID("madrid"))
        #expect(model.reachPoints.count == 3)
        #expect(model.reachStop?.name == "Zaragoza A-2 Fast")
    }
}
