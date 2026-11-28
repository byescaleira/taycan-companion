import Foundation
import TaycanCompanionData
import TaycanCompanionDomain
import Testing

struct GarageSelectionStoreTests {
    private let vehicles = ["taycan-4s", "macan-4-electric"].map {
        Vehicle(
            id: VehicleID($0), displayName: $0, modelLine: $0, modelYear: 2025,
            spec: VehicleSpec(
                grossBatteryKWh: 100, usableBatteryKWh: 95, maxDCChargingKW: 270,
                maxACChargingKW: 11))
    }

    private func store() -> GarageSelectionStore {
        GarageSelectionStore(suiteName: "GarageSelectionStoreTests.\(UUID().uuidString)")
    }

    @Test func remembersTheChosenVehicle() {
        let store = store()
        store.selectedID = VehicleID("macan-4-electric")
        #expect(store.resolve(in: vehicles)?.id == VehicleID("macan-4-electric"))
    }

    @Test func fallsBackToTheFirstVehicleWithoutAChoice() {
        #expect(store().resolve(in: vehicles)?.id == VehicleID("taycan-4s"))
    }

    @Test func fallsBackToTheFirstVehicleWhenTheChoiceNoLongerExists() {
        let store = store()
        store.selectedID = VehicleID("918-spyder")
        #expect(store.resolve(in: vehicles)?.id == VehicleID("taycan-4s"))
    }
}
