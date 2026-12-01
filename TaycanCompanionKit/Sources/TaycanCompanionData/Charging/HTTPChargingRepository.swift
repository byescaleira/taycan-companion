import Foundation
import TaycanCompanionDomain

public struct HTTPChargingRepository: ChargingRepository {
    private let client: BFFClient
    private let cache: VehicleSnapshotCache

    public init(client: BFFClient, cache: VehicleSnapshotCache) {
        self.client = client
        self.cache = cache
    }

    public func charging(for id: VehicleID) async throws -> ChargingReading {
        do {
            let dto: ChargingSessionDTO = try await client.get(path(id))
            try? await cache.save(dto)
            return try dto.reading(isFromCache: false)
        } catch TaycanCompanionError.offline {
            guard let cached = await cache.charging(for: id) else {
                throw TaycanCompanionError.offline
            }
            return try cached.reading(isFromCache: true)
        }
    }

    public func start(_ id: VehicleID) async throws -> ChargingReading {
        try await command(await client.send("POST", path(id) + "/start"))
    }

    public func stop(_ id: VehicleID) async throws -> ChargingReading {
        try await command(await client.send("POST", path(id) + "/stop"))
    }

    public func save(_ settings: ChargingSettings, for id: VehicleID) async throws
        -> ChargingReading
    {
        try await command(
            await client.send("PUT", path(id) + "/settings", body: ChargingSettingsDTO(settings)))
    }

    private func command(_ dto: ChargingSessionDTO) async throws -> ChargingReading {
        try? await cache.save(dto)
        return try dto.reading(isFromCache: false)
    }

    private func path(_ id: VehicleID) -> String {
        "vehicles/\(id.rawValue)/charging"
    }
}
