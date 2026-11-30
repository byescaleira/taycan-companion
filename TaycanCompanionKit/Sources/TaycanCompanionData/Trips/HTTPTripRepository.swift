import Foundation
import TaycanCompanionDomain

public struct HTTPTripRepository: TripRepository {
    private let client: BFFClient
    private let cache: VehicleSnapshotCache

    public init(client: BFFClient, cache: VehicleSnapshotCache) {
        self.client = client
        self.cache = cache
    }

    public func trips(for id: VehicleID) async throws -> TripReading {
        do {
            let dto: TripListDTO = try await client.get("vehicles/\(id.rawValue)/trips")
            try? await cache.save(dto)
            return dto.reading(isFromCache: false)
        } catch TaycanCompanionError.offline {
            guard let cached = await cache.trips(for: id) else {
                throw TaycanCompanionError.offline
            }
            return cached.reading(isFromCache: true)
        }
    }
}
