import Foundation
import TaycanCompanionData
import TaycanCompanionDomain
import Testing

struct GarageSelectionStoreTests {
    private func suite() -> String {
        "GarageSelectionStoreTests.\(UUID().uuidString)"
    }

    @Test func remembersTheChosenVehicleAcrossInstances() {
        let suite = suite()
        GarageSelectionStore(suiteName: suite).selectedID = VehicleID("macan-4-electric")
        #expect(GarageSelectionStore(suiteName: suite).selectedID == VehicleID("macan-4-electric"))
    }

    @Test func startsWithoutAChoice() {
        #expect(GarageSelectionStore(suiteName: suite()).selectedID == nil)
    }

    @Test func clearingTheChoiceForgetsIt() {
        let store = GarageSelectionStore(suiteName: suite())
        store.selectedID = VehicleID("taycan-4s")
        store.selectedID = nil
        #expect(store.selectedID == nil)
    }
}
