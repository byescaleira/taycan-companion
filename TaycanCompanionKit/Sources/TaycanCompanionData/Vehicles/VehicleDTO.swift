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

    struct Paint: Codable, Sendable {
        let name: String
        let light: String
        let dark: String
    }

    let id: String
    let displayName: String
    let modelLine: String
    let modelYear: Int
    let spec: Spec
    let paint: Paint?

    init(_ vehicle: Vehicle) {
        id = vehicle.id.rawValue
        displayName = vehicle.displayName
        modelLine = vehicle.modelLine
        modelYear = vehicle.modelYear
        spec = Spec(
            grossBatteryKwh: vehicle.spec.grossBatteryKWh,
            usableBatteryKwh: vehicle.spec.usableBatteryKWh,
            maxDcChargingKw: vehicle.spec.maxDCChargingKW,
            maxAcChargingKw: vehicle.spec.maxACChargingKW)
        paint =
            vehicle.paint.isNeutral
            ? nil
            : Paint(
                name: vehicle.paint.name, light: Self.hex(vehicle.paint.light),
                dark: Self.hex(vehicle.paint.dark))
    }

    static func hex(_ value: UInt32) -> String {
        "#" + String(format: "%06X", value)
    }

    var paintColor: PaintColor {
        guard let paint, let light = PaintColor.hex(paint.light),
            let dark = PaintColor.hex(paint.dark)
        else { return .neutral }
        return PaintColor(name: paint.name, light: light, dark: dark)
    }

    var vehicle: Vehicle {
        Vehicle(
            id: VehicleID(id), displayName: displayName, modelLine: modelLine,
            modelYear: modelYear,
            spec: VehicleSpec(
                grossBatteryKWh: spec.grossBatteryKwh, usableBatteryKWh: spec.usableBatteryKwh,
                maxDCChargingKW: spec.maxDcChargingKw, maxACChargingKW: spec.maxAcChargingKw),
            paint: paintColor)
    }
}
