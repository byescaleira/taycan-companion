import Foundation
import TaycanCompanionDomain

extension ChargingSimulator {
    struct Car: Codable, Sendable, Equatable {
        var spec: Spec
        var charger: ChargerKind
        var limit: Int
        var departure: DepartureSchedule?
        var phase: ChargingPhase
        var restPercent: Double
        var startPercent: Double
        var startedAt: Date?
        var endedAt: Date?
        var plannedStart: Date?
    }

    struct Spec: Codable, Sendable, Equatable {
        var usable: Double
        var dc: Double
        var ac: Double

        var vehicleSpec: VehicleSpec {
            VehicleSpec(
                grossBatteryKWh: usable, usableBatteryKWh: usable, maxDCChargingKW: dc,
                maxACChargingKW: ac)
        }
    }

    struct State: Codable, Sendable, Equatable {
        var speed: ChargingSpeed
        var cars: [String: Car]
    }

    static let fallback = Car(
        spec: Spec(usable: 1, dc: 1, ac: 1), charger: .unplugged, limit: 80, departure: nil,
        phase: .idle, restPercent: 0, startPercent: 0)

    static func seed() -> [String: Car] {
        guard let data = MockBFF.fixtureData("vehicles"),
            let object = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
            let vehicles = object["vehicles"] as? [[String: Any]]
        else { return [:] }
        var cars: [String: Car] = [:]
        for vehicle in vehicles {
            guard let id = vehicle["id"] as? String, let spec = vehicle["spec"] as? [String: Any],
                let status = MockBFF.fixtureData("\(id)-status"),
                let reading = try? JSONSerialization.jsonObject(with: status) as? [String: Any]
            else { continue }
            let percent = Double(reading["state_of_charge_percent"] as? Int ?? 0)
            let plugged = (reading["plug_state"] as? String ?? "unplugged") != "unplugged"
            cars[id] = Car(
                spec: Spec(
                    usable: spec["usable_battery_kwh"] as? Double ?? 0,
                    dc: spec["max_dc_charging_kw"] as? Double ?? 0,
                    ac: spec["max_ac_charging_kw"] as? Double ?? 0),
                charger: plugged ? .homeAC : .unplugged, limit: ChargeLimit.default.percent,
                departure: nil, phase: .idle, restPercent: percent, startPercent: percent)
        }
        return cars
    }
}
