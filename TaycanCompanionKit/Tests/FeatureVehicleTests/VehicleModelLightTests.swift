import Foundation
import TaycanCompanionDomain
import Testing

@testable import FeatureVehicle

@MainActor
struct VehicleModelLightTests {
    private func loaded(_ repository: StubVehicleRepository, saved: VehicleID? = nil) async
        -> VehicleModel
    {
        let model = VehicleModel(
            repository: repository, savedSelection: saved, remember: { _ in },
            locale: { Locale(identifier: "en_GB") })
        await model.load()
        return model
    }

    @Test func pluggedTaycanIsOn() async {
        #expect(await loaded(StubVehicleRepository()).chargeLight == .on)
    }

    @Test func unpluggedMacanIsOff() async {
        let model = await loaded(StubVehicleRepository(), saved: VehicleFixtures.macanID)
        #expect(model.chargeLight == .off)
    }

    @Test func chargingTaycanPulses() async {
        let repository = StubVehicleRepository()
        await repository.set(
            .success(
                VehicleReading(status: VehicleFixtures.taycan(plug: .charging), isFromCache: false)),
            for: VehicleFixtures.taycanID)
        #expect(await loaded(repository).chargeLight == .charging)
    }

    @Test func cachedReadingIsStale() async {
        let repository = StubVehicleRepository()
        await repository.set(
            .success(VehicleReading(status: VehicleFixtures.taycan(), isFromCache: true)),
            for: VehicleFixtures.taycanID)
        #expect(await loaded(repository).chargeLight == .stale)
    }

    @Test func noReadingIsOffAndNeutral() {
        let model = VehicleModel(
            repository: StubVehicleRepository(), savedSelection: nil, remember: { _ in })
        #expect(model.chargeLight == .off)
        #expect(model.paint == .neutral)
    }
}
