import Foundation
import TaycanCompanionDomain

public struct HTTPChargerRepository: ChargerRepository {
    private let client: BFFClient
    private let cache: VehicleSnapshotCache

    public init(client: BFFClient, cache: VehicleSnapshotCache) {
        self.client = client
        self.cache = cache
    }

    public func chargerMap() async throws -> ChargerMap {
        do {
            async let chargers: ChargerListDTO = client.get("chargers")
            async let destinations: DestinationListDTO = client.get("destinations")
            let (list, places) = try await (chargers, destinations)
            let dto = ChargerMapDTO(
                readAt: min(list.readAt, places.readAt), chargers: list.chargers,
                destinations: places.destinations)
            try? await cache.save(dto)
            return dto.map(isFromCache: false)
        } catch TaycanCompanionError.offline {
            guard let cached = await cache.chargerMap() else { throw TaycanCompanionError.offline }
            return cached.map(isFromCache: true)
        }
    }
}
