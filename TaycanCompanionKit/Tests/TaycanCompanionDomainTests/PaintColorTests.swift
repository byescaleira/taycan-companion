import TaycanCompanionDomain
import Testing

struct PaintColorTests {
    @Test func vehiclesDefaultToTheNeutralPaint() {
        let vehicle = Vehicle(
            id: VehicleID("car"), displayName: "Car", modelLine: "Line", modelYear: 2025,
            spec: VehicleSpec(
                grossBatteryKWh: 100, usableBatteryKWh: 95, maxDCChargingKW: 270,
                maxACChargingKW: 11))
        #expect(vehicle.paint == .neutral)
        #expect(vehicle.paint.isNeutral)
    }

    @Test(arguments: [("#5B8FB9", UInt32(0x5B8FB9)), ("A6D85A", UInt32(0xA6D85A))])
    func readsSixDigitHex(text: String, value: UInt32) {
        #expect(PaintColor.hex(text) == value)
    }

    @Test(arguments: ["", "#12345", "#GGGGGG", "#1234567"])
    func rejectsInvalidHex(text: String) {
        #expect(PaintColor.hex(text) == nil)
    }
}
