import Foundation
import TaycanCompanionDomain

struct VehicleListDTO: Codable, Sendable {
    let vehicles: [VehicleDTO]
}

struct VehicleDTO: Codable, Sendable {
    struct Spec: Codable, Sendable {
        let grossBatteryKwh: Double
        let usableBatteryKwh: Double
        let maxDcChargingKw: Double
        let maxAcChargingKw: Double
    }

    let id: String
    let displayName: String
    let modelLine: String
    let modelYear: Int
    let spec: Spec

    var vehicle: Vehicle {
        Vehicle(
            id: VehicleID(id), displayName: displayName, modelLine: modelLine,
            modelYear: modelYear,
            spec: VehicleSpec(
                grossBatteryKWh: spec.grossBatteryKwh, usableBatteryKWh: spec.usableBatteryKwh,
                maxDCChargingKW: spec.maxDcChargingKw, maxACChargingKW: spec.maxAcChargingKw))
    }
}
