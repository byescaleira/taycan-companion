import Foundation
import TaycanCompanionDomain
import Testing

@testable import FeatureCharging

@MainActor
struct ChargingModelLightTests {
    private func loaded(_ reading: ChargingReading) async -> ChargingModel {
        let repository = StubChargingRepository()
        await repository.set(.success(reading), for: ChargingFixtures.taycanID)
        let model = makeModel(repository: repository)
        await model.load()
        return model
    }

    @Test func pluggedAndIdleIsOnWithTheLimit() async {
        let model = await loaded(ChargingFixtures.reading())
        #expect(model.chargeLight == .on)
        #expect(model.limitFraction == 0.8)
    }

    @Test func chargingPulses() async {
        #expect(await loaded(ChargingFixtures.charging).chargeLight == .charging)
    }

    @Test func unpluggedIsOff() async {
        #expect(await loaded(ChargingFixtures.reading(charger: .unplugged)).chargeLight == .off)
    }

    @Test func cacheIsStale() async {
        #expect(await loaded(ChargingFixtures.reading(isFromCache: true)).chargeLight == .stale)
    }
}
