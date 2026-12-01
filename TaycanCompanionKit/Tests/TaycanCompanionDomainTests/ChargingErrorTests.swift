import TaycanCompanionDomain
import Testing

struct ChargingErrorTests {
    @Test func chargingErrorsExplainWhatToDo() {
        #expect(
            TaycanCompanionError.notPluggedIn.errorDescription
                == "Plug in the car to start charging.")
        #expect(TaycanCompanionError.atLimit(80).errorDescription == "Already at the 80% limit.")
        #expect(
            TaycanCompanionError.invalidLimit.errorDescription
                == "Choose a limit between 50% and 100%.")
    }

    @Test func sessionStartsOnlyWhenPluggedAndBelowTheLimit() {
        let base = ChargingSession(
            vehicleID: VehicleID("taycan-4s"), phase: .idle, charge: StateOfCharge(percent: 78),
            limit: .default, charger: .homeAC, readAt: .now)
        #expect(base.canStart)
        let unplugged = ChargingSession(
            vehicleID: base.vehicleID, phase: .idle, charge: base.charge, limit: .default,
            charger: .unplugged, readAt: .now)
        #expect(!unplugged.canStart)
        let full = ChargingSession(
            vehicleID: base.vehicleID, phase: .completed, charge: StateOfCharge(percent: 80),
            limit: .default, charger: .homeAC, readAt: .now)
        #expect(!full.canStart)
    }
}
