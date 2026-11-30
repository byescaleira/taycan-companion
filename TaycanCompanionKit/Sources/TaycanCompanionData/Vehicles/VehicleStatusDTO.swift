import Foundation
import TaycanCompanionDomain

struct VehicleStatusDTO: Codable, Sendable, Equatable {
    struct Cabin: Codable, Sendable, Equatable {
        let temperatureCelsius: Double
        let climateOn: Bool
    }

    struct Tires: Codable, Sendable, Equatable {
        let frontLeft: Double?
        let frontRight: Double?
        let rearLeft: Double?
        let rearRight: Double?
    }

    struct Location: Codable, Sendable, Equatable {
        let latitude: Double
        let longitude: Double
        let name: String
    }

    enum Plug: String, Codable, Sendable {
        case unplugged
        case pluggedIn = "plugged_in"
        case charging
    }

    let vehicleId: String
    let readAt: Date
    let stateOfChargePercent: Int
    let estimatedRangeKm: Double
    let plugState: Plug
    let lockState: LockState
    let cabin: Cabin
    let odometerKm: Double
    let tiresBar: Tires
    let chargingEndsAt: Date?
    let location: Location?

    init(_ status: VehicleStatus) {
        vehicleId = status.vehicleID.rawValue
        readAt = status.readAt
        stateOfChargePercent = status.charge.percent
        estimatedRangeKm = status.estimatedRange.converted(to: .kilometers).value
        plugState =
            switch status.plug {
            case .unplugged: .unplugged
            case .pluggedIn: .pluggedIn
            case .charging: .charging
            }
        lockState = status.lock
        cabin = Cabin(
            temperatureCelsius: status.cabin.temperature.converted(to: .celsius).value,
            climateOn: status.cabin.isClimateOn)
        odometerKm = status.odometer.converted(to: .kilometers).value
        let bar = { (value: Measurement<UnitPressure>?) in value?.converted(to: .bars).value }
        tiresBar = Tires(
            frontLeft: bar(status.tires.frontLeft), frontRight: bar(status.tires.frontRight),
            rearLeft: bar(status.tires.rearLeft), rearRight: bar(status.tires.rearRight))
        chargingEndsAt = status.chargingEndsAt
        location = status.location.map {
            Location(
                latitude: $0.coordinate.latitude, longitude: $0.coordinate.longitude, name: $0.name)
        }
    }

    var status: VehicleStatus {
        let bar = { (value: Double?) in
            value.map { Measurement(value: $0, unit: UnitPressure.bars) }
        }
        return VehicleStatus(
            vehicleID: VehicleID(vehicleId), readAt: readAt,
            charge: StateOfCharge(percent: stateOfChargePercent),
            estimatedRange: Measurement(value: estimatedRangeKm, unit: .kilometers),
            plug: plugState.domain, lock: lockState,
            cabin: CabinState(
                temperature: Measurement(value: cabin.temperatureCelsius, unit: .celsius),
                isClimateOn: cabin.climateOn),
            odometer: Measurement(value: odometerKm, unit: .kilometers),
            tires: TirePressures(
                frontLeft: bar(tiresBar.frontLeft), frontRight: bar(tiresBar.frontRight),
                rearLeft: bar(tiresBar.rearLeft), rearRight: bar(tiresBar.rearRight)),
            chargingEndsAt: chargingEndsAt,
            location: location.map {
                VehicleLocation(
                    coordinate: Coordinate(latitude: $0.latitude, longitude: $0.longitude),
                    name: $0.name)
            })
    }
}

extension VehicleStatusDTO.Plug {
    var domain: PlugState {
        switch self {
        case .unplugged: .unplugged
        case .pluggedIn: .pluggedIn
        case .charging: .charging
        }
    }
}

enum VehicleJSON {
    static func decoder() -> JSONDecoder {
        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        decoder.dateDecodingStrategy = .iso8601
        return decoder
    }

    static func encoder() -> JSONEncoder {
        let encoder = JSONEncoder()
        encoder.keyEncodingStrategy = .convertToSnakeCase
        encoder.dateEncodingStrategy = .iso8601
        encoder.outputFormatting = [.sortedKeys]
        return encoder
    }
}
