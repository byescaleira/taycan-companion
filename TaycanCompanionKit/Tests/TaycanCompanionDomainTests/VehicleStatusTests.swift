import Foundation
import TaycanCompanionDomain
import Testing

struct VehicleStatusTests {
    private func status(rearRight: Measurement<UnitPressure>?) -> VehicleStatus {
        let bar = Measurement(value: 2.5, unit: UnitPressure.bars)
        return VehicleStatus(
            vehicleID: VehicleID("macan-4-electric"), readAt: Date(timeIntervalSince1970: 0),
            charge: StateOfCharge(percent: 18),
            estimatedRange: Measurement(value: 98, unit: .kilometers), plug: .unplugged,
            lock: .unlocked,
            cabin: CabinState(
                temperature: Measurement(value: 19, unit: .celsius), isClimateOn: false),
            odometer: Measurement(value: 5_210, unit: .kilometers),
            tires: TirePressures(
                frontLeft: bar, frontRight: bar, rearLeft: bar, rearRight: rearRight))
    }

    @Test func aMissingTireReadingIsNil() {
        let tires = status(rearRight: nil).tires
        #expect(tires[.rearRight] == nil)
        #expect(tires[.frontLeft]?.value == 2.5)
    }

    @Test func statusesWithTheSameValuesAreEqual() {
        let first = status(rearRight: nil)
        let second = status(rearRight: nil)
        #expect(first == second)
        #expect(status(rearRight: nil) != status(rearRight: Measurement(value: 2.4, unit: .bars)))
    }

    @Test(arguments: PlugState.allCases)
    func onlyUnpluggedIsNotPlugged(plug: PlugState) {
        #expect(plug.isPlugged == (plug != .unplugged))
    }

    @Test func networkErrorsUseTheCarMessages() {
        #expect(TaycanCompanionError.offline.errorDescription == "Couldn't reach your car")
        #expect(
            TaycanCompanionError.server(statusCode: 500).errorDescription
                == "Couldn't reach your car")
        #expect(
            TaycanCompanionError.timeout.errorDescription == "This is taking too long. Try again.")
    }
}
