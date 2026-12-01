import Foundation
import TaycanCompanionDomain

public actor VehicleSnapshotCache {
    private let folder: URL

    public init(folder: URL) {
        self.folder = folder
    }

    public static var applicationSupportFolder: URL {
        URL.applicationSupportDirectory.appending(path: "VehicleSnapshots")
    }

    public static func applicationSupport() -> VehicleSnapshotCache {
        VehicleSnapshotCache(folder: applicationSupportFolder)
    }

    public func save(_ status: VehicleStatus) throws {
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        let data = try VehicleJSON.encoder().encode(VehicleStatusDTO(status))
        try data.write(to: url(for: status.vehicleID), options: .atomic)
    }

    public func save(_ vehicles: [Vehicle]) throws {
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        let data = try VehicleJSON.encoder().encode(
            VehicleListDTO(vehicles: vehicles.map(VehicleDTO.init)))
        try data.write(to: folder.appending(path: "vehicles.json"), options: .atomic)
    }

    public func vehicles() -> [Vehicle]? {
        guard let data = try? Data(contentsOf: folder.appending(path: "vehicles.json")) else {
            return nil
        }
        return try? VehicleJSON.decoder().decode(VehicleListDTO.self, from: data).vehicles.map(
            \.vehicle)
    }

    public func status(for id: VehicleID) -> VehicleStatus? {
        guard let data = try? Data(contentsOf: url(for: id)) else { return nil }
        return try? VehicleJSON.decoder().decode(VehicleStatusDTO.self, from: data).status
    }

    func save(_ charging: ChargingSessionDTO) throws {
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        let data = try VehicleJSON.encoder().encode(charging)
        try data.write(
            to: url(for: VehicleID(charging.vehicleId), prefix: "charging"), options: .atomic)
    }

    func charging(for id: VehicleID) -> ChargingSessionDTO? {
        guard let data = try? Data(contentsOf: url(for: id, prefix: "charging")) else { return nil }
        return try? VehicleJSON.decoder().decode(ChargingSessionDTO.self, from: data)
    }

    func save(_ trips: TripListDTO) throws {
        try write(trips, to: url(for: VehicleID(trips.vehicleId), prefix: "trips"))
    }

    func trips(for id: VehicleID) -> TripListDTO? {
        read(TripListDTO.self, from: url(for: id, prefix: "trips"))
    }

    func save(_ map: ChargerMapDTO) throws {
        try write(map, to: folder.appending(path: "charger-map.json"))
    }

    func chargerMap() -> ChargerMapDTO? {
        read(ChargerMapDTO.self, from: folder.appending(path: "charger-map.json"))
    }

    private func write(_ value: some Encodable, to url: URL) throws {
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        try VehicleJSON.encoder().encode(value).write(
            to: url, options: [.atomic, .completeFileProtection])
    }

    private func read<Value: Decodable>(_ type: Value.Type, from url: URL) -> Value? {
        guard let data = try? Data(contentsOf: url) else { return nil }
        return try? VehicleJSON.decoder().decode(type, from: data)
    }

    private func url(for id: VehicleID, prefix: String = "vehicle") -> URL {
        let name = id.rawValue.filter { $0.isLetter || $0.isNumber || $0 == "-" }
        return folder.appending(path: "\(prefix)-\(name).json")
    }
}
