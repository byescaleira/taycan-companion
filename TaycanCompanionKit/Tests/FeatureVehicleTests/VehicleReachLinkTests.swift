import FeatureCore
import Foundation
import TaycanCompanionDomain
import Testing

@testable import FeatureVehicle

@MainActor
struct VehicleReachLinkTests {
    @Test func heroFooterExplainsTheRangeEstimate() async {
        let model = VehicleModel(
            repository: StubVehicleRepository(), savedSelection: VehicleFixtures.taycanID,
            remember: { _ in })
        await model.load()
        #expect(model.heroFooter == "Range is the car's estimate.")
    }

    @Test func failedRefreshKeepsItsMessageBeforeTheRangeNote() async {
        let repository = StubVehicleRepository()
        let model = VehicleModel(
            repository: repository, savedSelection: VehicleFixtures.taycanID, remember: { _ in })
        await model.load()
        await repository.set(.failure(.server(statusCode: 500)), for: VehicleFixtures.taycanID)
        await model.refresh()
        #expect(
            model.heroFooter
                == "Couldn't refresh. Showing the last reading. Range is the car's estimate.")
    }
}
