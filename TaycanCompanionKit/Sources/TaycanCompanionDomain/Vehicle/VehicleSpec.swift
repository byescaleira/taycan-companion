import Foundation

public struct VehicleSpec: Hashable, Sendable {
    public let grossBatteryKWh: Double
    public let usableBatteryKWh: Double
    public let maxDCChargingKW: Double
    public let maxACChargingKW: Double

    public init(
        grossBatteryKWh: Double, usableBatteryKWh: Double, maxDCChargingKW: Double,
        maxACChargingKW: Double
    ) {
        self.grossBatteryKWh = grossBatteryKWh
        self.usableBatteryKWh = usableBatteryKWh
        self.maxDCChargingKW = maxDCChargingKW
        self.maxACChargingKW = maxACChargingKW
    }
}
