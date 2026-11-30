import FeatureCharging
import Foundation
import TaycanCompanionDomain
import Testing

@MainActor
struct ChargingModelScheduleTests {
    let evening = ChargingFixtures.date(29, 22, 0)

    func macanAtHome(
        _ repository: StubChargingRepository? = nil, departure: DepartureSchedule? = nil
    )
        async -> ChargingModel
    {
        let reading = ChargingFixtures.reading(
            ChargingFixtures.macanID, percent: 18, charger: .homeAC, departure: departure,
            readAt: evening)
        let repository =
            repository
            ?? StubChargingRepository(readings: [ChargingFixtures.macanID: .success(reading)])
        if let repository = Optional(repository) {
            await repository.set(.success(reading), for: ChargingFixtures.macanID)
        }
        let model = makeModel(repository: repository, saved: ChargingFixtures.macanID, now: evening)
        await model.load()
        return model
    }

    @Test func emptyScheduleExplainsWithAnExample() async {
        let model = await macanAtHome()
        #expect(spaced(model.scheduleSummary) == "Off")
        #expect(
            spaced(model.scheduleFooter)
                == "Set a departure time and the car is ready when you leave. For example, ready by 7:30 AM."
        )
    }

    @Test func draftStartsAtSevenThirtyAndEighty() async {
        let model = await macanAtHome()
        let draft = model.makeDraft()
        #expect(draft.limit == 80)
        #expect(draft.departure == ChargingFixtures.date(30, 7, 30))
        #expect(spaced(model.estimateText(for: draft)) == "Starts at 1:53 AM · Ready by 7:30 AM")
        #expect(spaced(model.warning(for: draft)) == nil)
    }

    @Test func earlyDepartureWarnsWithTheExpectedCharge() async {
        let model = await macanAtHome()
        var draft = model.makeDraft()
        draft.departure = ChargingFixtures.date(30, 3, 0)
        #expect(spaced(model.warning(for: draft)) == "Can't reach 80% by 3:00 AM. Expected 75%.")
    }

    @Test func savingSendsTheScheduleAndShowsTheSummary() async {
        let repository = StubChargingRepository()
        let model = await macanAtHome(repository)
        let saved = await model.saveSchedule(model.makeDraft())
        #expect(saved)
        #expect(
            await repository.saved?.departure
                == DepartureSchedule(hour: 7, minute: 30, isEnabled: true))
        #expect(spaced(model.scheduleSummary) == "Ready by 7:30 AM · 80%")
    }

    @Test func failedSaveKeepsTheSheetOpenWithTheMessage() async {
        let repository = StubChargingRepository()
        await repository.setSave(.failure(.server(statusCode: 500)))
        let model = await macanAtHome(repository)
        let saved = await model.saveSchedule(model.makeDraft())
        #expect(!saved)
        #expect(model.scheduleErrorText == "Couldn't save the schedule. Try again.")
    }

    @Test func removingTheScheduleTurnsItOff() async {
        let repository = StubChargingRepository()
        let model = await macanAtHome(
            repository, departure: DepartureSchedule(hour: 7, minute: 30, isEnabled: true))
        #expect(model.hasSchedule)
        let removed = await model.removeSchedule()
        #expect(removed)
        #expect(await repository.saved?.departure == nil)
        #expect(spaced(model.scheduleSummary) == "Off")
    }

    @Test func offlineBlocksSaving() async {
        let reading = ChargingFixtures.reading(
            ChargingFixtures.macanID, percent: 18, charger: .homeAC, readAt: evening,
            isFromCache: true)
        let repository = StubChargingRepository(readings: [
            ChargingFixtures.macanID: .success(reading)
        ])
        let model = makeModel(repository: repository, saved: ChargingFixtures.macanID, now: evening)
        await model.load()
        #expect(
            model.scheduleSaveBlocker == "You're offline. The schedule can't be saved right now.")
        #expect(!(await model.saveSchedule(model.makeDraft())))
    }
}
