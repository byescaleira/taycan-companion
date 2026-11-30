import FeatureCore
import Foundation
import TaycanCompanionDomain
import Testing

@testable import FeatureVehicle

@MainActor
struct VehicleChargingLineTests {
    private func model(_ status: VehicleStatus) async -> VehicleModel {
        let reading = VehicleReading(status: status, isFromCache: false)
        let model = VehicleModel(
            repository: StubVehicleRepository(results: [status.vehicleID: .success(reading)]),
            savedSelection: status.vehicleID, remember: { _ in },
            locale: { Locale(identifier: "en_US") })
        await model.load()
        return model
    }

    @Test func chargingCarLeadsToTheChargingTab() async throws {
        let base = VehicleFixtures.taycan(plug: .charging)
        let status = VehicleStatus(
            vehicleID: base.vehicleID, readAt: base.readAt, charge: base.charge,
            estimatedRange: base.estimatedRange, plug: .charging, lock: base.lock,
            cabin: base.cabin, odometer: base.odometer, tires: base.tires,
            chargingEndsAt: base.readAt.addingTimeInterval(10.58 * 60))
        let line = try #require(await model(status).chargingLine())
        #expect(line.hasPrefix("Charging · full at "))
    }

    @Test func carNotChargingHasNoLine() async {
        #expect(await model(VehicleFixtures.taycan()).chargingLine() == nil)
    }

    @Test func chargingTabSitsBetweenVehicleAndSettings() {
        #expect(AppSection.allCases == [.vehicle, .charging, .trips, .map, .settings])
        #expect(AppSection.charging.systemImage == "bolt.car")
        #expect(AppSection.charging.title == "Charging")
    }
}
