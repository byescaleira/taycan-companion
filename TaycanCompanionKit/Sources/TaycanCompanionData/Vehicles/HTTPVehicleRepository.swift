import Foundation
import TaycanCompanionDomain

public struct HTTPVehicleRepository: VehicleRepository {
    private let client: BFFClient
    private let cache: VehicleSnapshotCache

    public init(baseURL: URL, session: URLSession, cache: VehicleSnapshotCache) {
        self.init(client: BFFClient(baseURL: baseURL, session: session), cache: cache)
    }

    public init(client: BFFClient, cache: VehicleSnapshotCache) {
        self.client = client
        self.cache = cache
    }

    public func vehicles() async throws -> [Vehicle] {
        do {
            let list: VehicleListDTO = try await client.get("vehicles")
            let vehicles = list.vehicles.map(\.vehicle)
            try? await cache.save(vehicles)
            return vehicles
        } catch TaycanCompanionError.offline {
            guard let cached = await cache.vehicles() else { throw TaycanCompanionError.offline }
            return cached
        }
    }

    public func status(for id: VehicleID) async throws -> VehicleReading {
        do {
            let dto: VehicleStatusDTO = try await client.get("vehicles/\(id.rawValue)/status")
            let status = dto.status
            try? await cache.save(status)
            return VehicleReading(status: status, isFromCache: false)
        } catch TaycanCompanionError.offline {
            guard let cached = await cache.status(for: id) else {
                throw TaycanCompanionError.offline
            }
            return VehicleReading(status: cached, isFromCache: true)
        }
    }
}
