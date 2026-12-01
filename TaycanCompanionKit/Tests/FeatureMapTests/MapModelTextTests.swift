import FeatureMap
import Foundation
import TaycanCompanionDomain
import Testing

@MainActor
struct MapModelTextTests {
    func charger(_ model: MapModel, _ id: String) throws -> PublicCharger {
        try #require(model.map?.chargers.first { $0.id == ChargerID(id) })
    }

    func value(_ display: ChargerSheetDisplay, _ id: String) -> String? {
        display.lines.first { $0.id == id }?.value
    }

    @Test func rowsShowKindPowerDistanceAndSpots() async throws {
        let model = makeMapModel()
        await model.load()
        let portVell = model.row(try charger(model, "portvell"))
        #expect(portVell.detail == "AC · 22 kW · 2.2 km")
        #expect(portVell.spots == "0 of 6 free")
        let glories = model.row(try charger(model, "glories"))
        #expect(glories.detail == "Fast (DC) · 300 kW · 2.3 km")
        #expect(glories.spots == "4 of 6 free")
        let badalona = model.row(try charger(model, "badalona"))
        #expect(badalona.spots == "Unavailable")
    }

    @Test func macanSheetTimesFollowTheChargerPower() async throws {
        let model = makeMapModel(saved: MapFixtures.macanID)
        await model.load()
        let diagonal = model.sheet(for: try charger(model, "diagonal"))
        #expect(value(diagonal, "eighty") == "80% in 25 min here")
        #expect(spaced(value(diagonal, "spots")) == "2 of 4 free · 10:00 AM")
        #expect(value(diagonal, "distance") == "4.8 km")
        #expect(value(diagonal, "power") == "150 kW")
        #expect(value(diagonal, "connectors") == "CCS2")
        let glories = model.sheet(for: try charger(model, "glories"))
        #expect(value(glories, "eighty") == "80% in 18 min here")
        let sants = model.sheet(for: try charger(model, "sants"))
        #expect(value(sants, "eighty") == "80% in 5 hr, 22 min here")
    }

    @Test func aboveEightyPercentSaysSo() async throws {
        let garage = StubMapGarage()
        await garage.set(
            .success(MapFixtures.status(MapFixtures.taycanID, percent: 82, range: 475)),
            for: MapFixtures.taycanID)
        let model = makeMapModel(garage: garage)
        await model.load()
        let glories = model.sheet(for: try charger(model, "glories"))
        #expect(value(glories, "eighty") == "Already above 80%")
    }

    @Test func sheetWithoutSpotsIsUnavailable() async throws {
        let model = makeMapModel()
        await model.load()
        let badalona = model.sheet(for: try charger(model, "badalona"))
        #expect(value(badalona, "spots") == "Unavailable")
        #expect(badalona.footer == "Sample chargers and destinations for this demo.")
    }

    @Test func germanUsesCommas() async throws {
        let model = makeMapModel(locale: Locale(identifier: "de_DE"))
        await model.load()
        let glories = model.row(try charger(model, "glories"))
        #expect(glories.detail.contains("2,3 km"))
    }
}
