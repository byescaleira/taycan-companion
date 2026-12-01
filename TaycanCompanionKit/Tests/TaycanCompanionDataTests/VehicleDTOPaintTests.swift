import Foundation
import Testing

@testable import TaycanCompanionData
@testable import TaycanCompanionDomain

struct VehicleDTOPaintTests {
    private func decode(paint: [String: String]?) throws -> Vehicle {
        var object: [String: Any] = [
            "id": "taycan-4s", "display_name": "Taycan 4S", "model_line": "Taycan",
            "model_year": 2025,
            "spec": [
                "gross_battery_kwh": 105, "usable_battery_kwh": 97, "max_dc_charging_kw": 320,
                "max_ac_charging_kw": 11,
            ],
        ]
        if let paint { object["paint"] = paint }
        let data = try JSONSerialization.data(withJSONObject: object)
        return try VehicleJSON.decoder().decode(VehicleDTO.self, from: data).vehicle
    }

    @Test func readsThePaint() throws {
        let vehicle = try decode(paint: ["name": "Ice Blue", "light": "#5B8FB9", "dark": "#8DB8DA"])
        #expect(vehicle.paint == PaintColor(name: "Ice Blue", light: 0x5B8FB9, dark: 0x8DB8DA))
    }

    @Test func oldJSONWithoutPaintIsNeutral() throws {
        #expect(try decode(paint: nil).paint == .neutral)
    }

    @Test func invalidHexIsNeutral() throws {
        let vehicle = try decode(paint: ["name": "Odd", "light": "blue", "dark": "#8DB8DA"])
        #expect(vehicle.paint == .neutral)
    }

    @Test func paintSurvivesTheCacheRoundTrip() throws {
        let original = try decode(
            paint: ["name": "Acid Green", "light": "#5E8C1F", "dark": "#A6D85A"])
        let data = try VehicleJSON.encoder().encode(VehicleDTO(original))
        let decoded = try VehicleJSON.decoder().decode(VehicleDTO.self, from: data).vehicle
        #expect(decoded.paint == original.paint)
    }
}
