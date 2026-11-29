import FeatureCharging
import Foundation
import TaycanCompanionDomain
import Testing

@MainActor
struct ChargingModelTests {
    @Test func opensOnTheFirstCarAtHome() async {
        let model = makeModel()
        await model.load()
        #expect(model.phase == .ready)
        #expect(model.selectedVehicle?.displayName == "Taycan 4S")
        #expect(model.reading?.session.charger == .homeAC)
    }

    @Test func startingStartsTheLiveActivity() async {
        let activities = FakeActivities()
        let model = makeModel(activities: activities)
        await model.load()
        await model.start()
        #expect(model.reading?.session.phase == .charging)
        #expect(activities.plans.last == .start)
        #expect(activities.snapshots[ChargingFixtures.taycanID]?.percent == 78)
    }

    @Test func stoppingEndsTheLiveActivity() async {
        let activities = FakeActivities()
        let model = makeModel(activities: activities)
        await model.load()
        await model.start()
        await model.stop()
        #expect(model.reading?.session.phase == .idle)
        #expect(activities.plans.last == .end)
        #expect(activities.snapshots.isEmpty)
    }

    @Test func failedStopKeepsTheSessionAndReadsAgain() async {
        let repository = StubChargingRepository()
        let model = makeModel(repository: repository)
        await model.load()
        await model.start()
        await repository.set(.success(ChargingFixtures.charging), for: ChargingFixtures.taycanID)
        await repository.setStop(.failure(.server(statusCode: 500)))
        let readsBefore = await repository.reads
        await model.stop()
        #expect(model.reading?.session.phase == .charging)
        #expect(model.footer == "Couldn't stop charging. Try again.")
        #expect(await repository.reads == readsBefore + 1)
    }

    @Test func failedStartExplainsAndReadsAgain() async {
        let repository = StubChargingRepository()
        await repository.setStart(.failure(.server(statusCode: 500)))
        let model = makeModel(repository: repository)
        await model.load()
        await model.start()
        #expect(model.reading?.session.phase == .idle)
        #expect(model.footer == "Couldn't start charging. Try again.")
    }

    @Test func timedOutCommandUsesItsOwnMessageAndShowsWhatTheBFFSays() async {
        let repository = StubChargingRepository()
        await repository.setStart(.failure(.timeout))
        let model = makeModel(repository: repository)
        await model.load()
        await repository.set(.success(ChargingFixtures.charging), for: ChargingFixtures.taycanID)
        await model.start()
        #expect(model.footer == "This is taking too long. Try again.")
        #expect(model.reading?.session.phase == .charging)
    }

    @Test func offlineDisablesCommands() async {
        let repository = StubChargingRepository(readings: [
            ChargingFixtures.taycanID: .success(ChargingFixtures.reading(isFromCache: true))
        ])
        let model = makeModel(repository: repository)
        await model.load()
        #expect(model.isOffline)
        #expect(model.display()?.action == .start(isEnabled: false))
        #expect(model.footer == "You're offline. Charging can't be changed right now.")
        await model.start()
        #expect(model.reading?.session.phase == .idle)
    }

    @Test func offlineWithoutCacheFailsTheScreen() async {
        let repository = StubChargingRepository(readings: [
            ChargingFixtures.taycanID: .failure(.offline)
        ])
        let model = makeModel(repository: repository)
        await model.load()
        #expect(model.phase == .failed(.offline))
    }

    @Test func serverErrorWithoutAReadingFailsAndTryAgainRecovers() async {
        let repository = StubChargingRepository(readings: [
            ChargingFixtures.taycanID: .failure(.server(statusCode: 500))
        ])
        let model = makeModel(repository: repository)
        await model.load()
        #expect(model.phase == .failed(.server(statusCode: 500)))
        await repository.set(.success(ChargingFixtures.reading()), for: ChargingFixtures.taycanID)
        await model.refresh()
        #expect(model.phase == .ready)
    }

    @Test func failedRefreshKeepsTheLastResult() async {
        let repository = StubChargingRepository(readings: [
            ChargingFixtures.taycanID: .success(
                ChargingFixtures.reading(
                    phase: .completed, percent: 80, energy: 1.94, startedAt: ChargingFixtures.now,
                    endsAt: ChargingFixtures.now.addingTimeInterval(10.58 * 60)))
        ])
        let model = makeModel(repository: repository)
        await model.load()
        await repository.set(.failure(.server(statusCode: 500)), for: ChargingFixtures.taycanID)
        await model.refresh()
        #expect(model.reading?.session.phase == .completed)
        #expect(model.footer == "Couldn't refresh. Showing the last reading.")
    }

    @Test func liveActivitiesOffShowTheNotice() async {
        let activities = FakeActivities()
        activities.areActivitiesEnabled = false
        let model = makeModel(activities: activities)
        await model.load()
        #expect(
            model.activitiesNotice
                == "Live Activities are off. Turn them on in Settings › Taycan Companion Concept to follow the charge from the Lock Screen."
        )
    }

    @Test func unpluggedCarShowsThePlugInMessage() async {
        let model = makeModel(saved: ChargingFixtures.macanID)
        await model.load()
        #expect(model.isUnplugged)
        #expect(
            model.unpluggedText
                == "The Macan 4 Electric is at 18%. Plug it in, or choose a charger in Settings › Demo."
        )
    }

    @Test func pollReadsAgainWhileCharging() async throws {
        let repository = StubChargingRepository(readings: [
            ChargingFixtures.taycanID: .success(ChargingFixtures.charging)
        ])
        let model = makeModel(repository: repository, pollInterval: .milliseconds(20))
        await model.load()
        let polling = Task { await model.poll() }
        try await Task.sleep(for: .milliseconds(150))
        polling.cancel()
        let reads = await repository.reads
        #expect(reads > 2)
        try await Task.sleep(for: .milliseconds(80))
        #expect(await repository.reads <= reads + 1)
    }

    @Test func pollIdlesWhenNotCharging() async throws {
        let repository = StubChargingRepository()
        let model = makeModel(repository: repository, pollInterval: .milliseconds(20))
        await model.load()
        let polling = Task { await model.poll() }
        try await Task.sleep(for: .milliseconds(100))
        polling.cancel()
        #expect(await repository.reads == 1)
    }

    @Test func switchingCarsDropsTheOldReading() async {
        let model = makeModel()
        await model.load()
        model.select(ChargingFixtures.macanID)
        #expect(model.reading == nil)
        #expect(model.phase == .loading)
        await model.load()
        #expect(model.reading?.session.vehicleID == ChargingFixtures.macanID)
    }
}

actor SlowStartRepository: ChargingRepository {
    let base = StubChargingRepository()

    func charging(for id: VehicleID) async throws -> ChargingReading {
        try await base.charging(for: id)
    }

    func start(_ id: VehicleID) async throws -> ChargingReading {
        try await Task.sleep(for: .milliseconds(100))
        throw TaycanCompanionError.server(statusCode: 500)
    }

    func stop(_ id: VehicleID) async throws -> ChargingReading { try await base.stop(id) }

    func save(_ settings: ChargingSettings, for id: VehicleID) async throws -> ChargingReading {
        try await base.save(settings, for: id)
    }
}

@MainActor
struct ChargingModelSwitchTests {
    @Test func switchingCarsDuringACommandNeverLocksTheButtons() async throws {
        let model = ChargingModel(
            repository: SlowStartRepository(), garage: StubGarage(), activities: FakeActivities(),
            savedSelection: nil, remember: { _ in }, now: { ChargingFixtures.now },
            calendar: ChargingFixtures.calendar, locale: { Locale(identifier: "en_US") })
        await model.load()
        let starting = Task { await model.start() }
        try await Task.sleep(for: .milliseconds(20))
        #expect(model.isSending)
        model.select(ChargingFixtures.macanID)
        #expect(!model.isSending)
        await starting.value
        #expect(!model.isSending)
    }
}
