import Foundation
import TaycanCompanionDomain

enum VehicleFixtures {
    static let readAt = Date(timeIntervalSince1970: 1_795_870_000)
    static let taycanID = VehicleID("taycan-4s")
    static let macanID = VehicleID("macan-4-electric")

    static let vehicles = [
        Vehicle(
            id: taycanID, displayName: "Taycan 4S", modelLine: "Taycan", modelYear: 2025,
            spec: VehicleSpec(
                grossBatteryKWh: 105, usableBatteryKWh: 97, maxDCChargingKW: 320,
                maxACChargingKW: 11)),
        Vehicle(
            id: macanID, displayName: "Macan 4 Electric", modelLine: "Macan", modelYear: 2025,
            spec: VehicleSpec(
                grossBatteryKWh: 100, usableBatteryKWh: 95, maxDCChargingKW: 270,
                maxACChargingKW: 11)),
    ]

    static func taycan(
        percent: Int = 78, plug: PlugState = .pluggedIn, readAt: Date = readAt
    ) -> VehicleStatus {
        let front = Measurement(value: 2.6, unit: UnitPressure.bars)
        let rear = Measurement(value: 2.5, unit: UnitPressure.bars)
        return VehicleStatus(
            vehicleID: taycanID, readAt: readAt, charge: StateOfCharge(percent: percent),
            estimatedRange: Measurement(value: 452, unit: .kilometers), plug: plug, lock: .locked,
            cabin: CabinState(
                temperature: Measurement(value: 21, unit: .celsius), isClimateOn: false),
            odometer: Measurement(value: 12_480, unit: .kilometers),
            tires: TirePressures(
                frontLeft: front, frontRight: front, rearLeft: rear, rearRight: rear))
    }

    static func macan(readAt: Date = readAt) -> VehicleStatus {
        let tire = Measurement(value: 2.5, unit: UnitPressure.bars)
        return VehicleStatus(
            vehicleID: macanID, readAt: readAt, charge: StateOfCharge(percent: 18),
            estimatedRange: Measurement(value: 98, unit: .kilometers), plug: .unplugged,
            lock: .unlocked,
            cabin: CabinState(
                temperature: Measurement(value: 19, unit: .celsius), isClimateOn: false),
            odometer: Measurement(value: 5_210, unit: .kilometers),
            tires: TirePressures(frontLeft: tire, frontRight: tire, rearLeft: tire, rearRight: nil))
    }
}

actor StubVehicleRepository: VehicleRepository {
    var results: [VehicleID: Result<VehicleReading, TaycanCompanionError>]
    var delays: [VehicleID: Duration]
    var listError: TaycanCompanionError?
    private(set) var statusCalls = 0

    init(
        results: [VehicleID: Result<VehicleReading, TaycanCompanionError>] = [
            VehicleFixtures.taycanID: .success(
                VehicleReading(status: VehicleFixtures.taycan(), isFromCache: false)),
            VehicleFixtures.macanID: .success(
                VehicleReading(status: VehicleFixtures.macan(), isFromCache: false)),
        ], delays: [VehicleID: Duration] = [:], listError: TaycanCompanionError? = nil
    ) {
        self.results = results
        self.delays = delays
        self.listError = listError
    }

    func set(_ result: Result<VehicleReading, TaycanCompanionError>, for id: VehicleID) {
        results[id] = result
    }

    func vehicles() async throws -> [Vehicle] {
        if let listError { throw listError }
        return VehicleFixtures.vehicles
    }

    func status(for id: VehicleID) async throws -> VehicleReading {
        statusCalls += 1
        if let delay = delays[id] { try await Task.sleep(for: delay) }
        guard let result = results[id] else { throw TaycanCompanionError.server(statusCode: 404) }
        return try result.get()
    }
}
