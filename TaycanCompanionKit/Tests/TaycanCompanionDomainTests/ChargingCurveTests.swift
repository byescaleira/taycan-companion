import Foundation
import TaycanCompanionDomain
import Testing

enum SampleSpecs {
    static let taycan = VehicleSpec(
        grossBatteryKWh: 105, usableBatteryKWh: 97, maxDCChargingKW: 320, maxACChargingKW: 11)
    static let macan = VehicleSpec(
        grossBatteryKWh: 100, usableBatteryKWh: 95, maxDCChargingKW: 270, maxACChargingKW: 11)
}

struct ChargingCurveTests {
    func minutes(_ duration: Duration?) -> Double {
        (duration?.seconds ?? .nan) / 60
    }

    @Test func taycanFastChargesTenToEightyInAboutEighteenMinutes() {
        let time = minutes(
            ChargingCurve.duration(from: 10, to: 80, charger: .fastDC, spec: SampleSpecs.taycan))
        #expect(time >= 15 && time <= 20)
    }

    @Test func macanFastChargesTenToEightyInAboutTwentyOneMinutes() {
        let time = minutes(
            ChargingCurve.duration(from: 10, to: 80, charger: .fastDC, spec: SampleSpecs.macan))
        #expect(time >= 18 && time <= 22)
    }

    @Test func macanFastChargesEighteenToEightyInEighteenMinutes() {
        let time = minutes(
            ChargingCurve.duration(from: 18, to: 80, charger: .fastDC, spec: SampleSpecs.macan))
        #expect(time.rounded(.up) == 18)
    }

    @Test func macanAtHomeChargesEighteenToEightyInFiveHoursTwentyTwo() {
        let time = minutes(
            ChargingCurve.duration(from: 18, to: 80, charger: .homeAC, spec: SampleSpecs.macan))
        #expect(time.rounded(.up) == 5 * 60 + 22)
    }

    @Test func taycanAtHomeChargesSeventyEightToEightyInElevenMinutes() {
        let time = minutes(
            ChargingCurve.duration(from: 78, to: 80, charger: .homeAC, spec: SampleSpecs.taycan))
        #expect(time.rounded(.up) == 11)
    }

    @Test func fastDemoSpeedDividesTheDurationBySixty() {
        let time = minutes(
            ChargingCurve.duration(
                from: 18, to: 80, charger: .homeAC, spec: SampleSpecs.macan, speed: .fast))
        #expect(time.rounded(.up) == 6)
    }

    @Test func nothingToChargeTakesNoTime() {
        #expect(
            ChargingCurve.duration(from: 80, to: 80, charger: .homeAC, spec: SampleSpecs.taycan)
                == .zero)
    }

    @Test func unpluggedHasNoDuration() {
        #expect(
            ChargingCurve.duration(from: 18, to: 80, charger: .unplugged, spec: SampleSpecs.macan)
                == nil)
    }

    @Test(arguments: [(40.0, 320.0), (50.0, 320.0), (80.0, 96.0), (100.0, 32.0)])
    func fastChargingTapersAfterHalf(percent: Double, power: Double) {
        let value = ChargingCurve.power(
            percent: percent, charger: .fastDC, spec: SampleSpecs.taycan)
        #expect(abs(value - power) < 0.001)
    }

    @Test(arguments: [(50.0, 11.0), (90.0, 11.0), (100.0, 3.0)])
    func homeChargingTapersAfterNinety(percent: Double, power: Double) {
        let value = ChargingCurve.power(
            percent: percent, charger: .homeAC, spec: SampleSpecs.taycan)
        #expect(abs(value - power) < 0.001)
    }

    @Test func percentAfterSixMinutesAtHomeIsSeventyNine() {
        let percent = ChargingCurve.percent(
            after: .seconds(6 * 60), from: 78, limit: .default, charger: .homeAC,
            spec: SampleSpecs.taycan)
        #expect(Int(percent.rounded(.down)) == 79)
    }

    @Test func percentNeverPassesTheLimit() {
        let percent = ChargingCurve.percent(
            after: .seconds(10 * 3600), from: 78, limit: .default, charger: .homeAC,
            spec: SampleSpecs.taycan)
        #expect(percent == 80)
    }
}
