import Foundation
import TaycanCompanionDomain

public actor VehicleSnapshotCache {
    private let folder: URL

    public init(folder: URL) {
        self.folder = folder
    }

    public static func applicationSupport() -> VehicleSnapshotCache {
        VehicleSnapshotCache(
            folder: URL.applicationSupportDirectory.appending(path: "VehicleSnapshots"))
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

    private func url(for id: VehicleID) -> URL {
        let name = id.rawValue.filter { $0.isLetter || $0.isNumber || $0 == "-" }
        return folder.appending(path: "vehicle-\(name).json")
    }
}
