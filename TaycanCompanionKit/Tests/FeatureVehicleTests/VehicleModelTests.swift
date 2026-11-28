import Foundation
import TaycanCompanionDomain
import Testing

@testable import FeatureVehicle

@MainActor
struct VehicleModelTests {
    private func model(
        _ repository: StubVehicleRepository = StubVehicleRepository(),
        saved: VehicleID? = nil, remembered: ((VehicleID) -> Void)? = nil
    ) -> VehicleModel {
        VehicleModel(
            repository: repository, savedSelection: saved, remember: remembered ?? { _ in },
            locale: { Locale(identifier: "en_GB") })
    }

    @Test func opensOnTheFirstVehicleWithoutASavedChoice() async {
        let model = model()
        await model.load()
        #expect(model.selectedVehicle?.displayName == "Taycan 4S")
        #expect(model.phase == .ready)
        #expect(model.reading?.status.charge.percent == 78)
    }

    @Test func opensOnTheSavedVehicle() async {
        let model = model(saved: VehicleFixtures.macanID)
        await model.load()
        #expect(model.selectedVehicle?.displayName == "Macan 4 Electric")
    }

    @Test func anUnknownSavedChoiceFallsBackToTheFirstVehicle() async {
        let model = model(saved: VehicleID("918-spyder"))
        await model.load()
        #expect(model.selectedID == VehicleFixtures.taycanID)
    }

    @Test func choosingAVehicleIsRemembered() async {
        var remembered: [VehicleID] = []
        let model = model(remembered: { remembered.append($0) })
        await model.load()
        model.select(VehicleFixtures.macanID)
        await model.load()
        #expect(remembered == [VehicleFixtures.macanID])
        #expect(model.reading?.status.vehicleID == VehicleFixtures.macanID)
    }

    @Test func serverErrorWithoutAReadingFailsTheScreen() async {
        let repository = StubVehicleRepository(results: [
            VehicleFixtures.taycanID: .failure(.server(statusCode: 500))
        ])
        let model = model(repository)
        await model.load()
        #expect(model.phase == .failed(.server(statusCode: 500)))
        #expect(model.reading == nil)
    }

    @Test func tryAgainAfterAnErrorShowsTheReading() async {
        let repository = StubVehicleRepository(results: [
            VehicleFixtures.taycanID: .failure(.server(statusCode: 500))
        ])
        let model = model(repository)
        await model.load()
        await repository.set(
            .success(VehicleReading(status: VehicleFixtures.taycan(), isFromCache: false)),
            for: VehicleFixtures.taycanID)
        await model.refresh()
        #expect(model.phase == .ready)
        #expect(model.reading != nil)
    }

    @Test func aFailedRefreshKeepsTheReadingAndExplainsInTheFooter() async {
        let repository = StubVehicleRepository()
        let model = model(repository)
        await model.load()
        await repository.set(.failure(.server(statusCode: 500)), for: VehicleFixtures.taycanID)
        await model.refresh()
        #expect(model.reading?.status.charge.percent == 78)
        #expect(model.phase == .ready)
        #expect(model.refreshFooter == "Couldn't refresh. Showing the last reading.")
    }

    @Test func timeoutUsesItsOwnMessage() async {
        let repository = StubVehicleRepository(results: [
            VehicleFixtures.taycanID: .failure(.timeout)
        ])
        let model = model(repository)
        await model.load()
        guard case .failed(let error) = model.phase else {
            Issue.record("expected a failure")
            return
        }
        #expect(error.errorDescription == "This is taking too long. Try again.")
    }

    @Test func offlineWithoutCacheFailsTheScreen() async {
        let repository = StubVehicleRepository(results: [
            VehicleFixtures.taycanID: .failure(.offline)
        ])
        let model = model(repository)
        await model.load()
        #expect(model.phase == .failed(.offline))
        #expect(TaycanCompanionError.offline.errorDescription == "Couldn't reach your car")
    }

    @Test func switchingVehiclesWhileLoadingNeverShowsTheOldReading() async {
        let repository = StubVehicleRepository(delays: [
            VehicleFixtures.taycanID: .milliseconds(300)
        ])
        let model = model(repository)
        let first = Task { await model.load() }
        while await repository.statusCalls == 0 { await Task.yield() }
        model.select(VehicleFixtures.macanID)
        await model.load()
        await first.value
        #expect(model.selectedID == VehicleFixtures.macanID)
        #expect(model.reading?.status.vehicleID == VehicleFixtures.macanID)
    }

    @Test func selectingTheCurrentVehicleDoesNothing() async {
        var remembered = 0
        let model = model(remembered: { _ in remembered += 1 })
        await model.load()
        model.select(VehicleFixtures.taycanID)
        #expect(remembered == 0)
        #expect(model.reading != nil)
    }

    @Test func aFailedVehicleListFailsTheScreen() async {
        let model = model(StubVehicleRepository(listError: .offline))
        await model.load()
        #expect(model.phase == .failed(.offline))
        #expect(model.vehicles.isEmpty)
    }
}
