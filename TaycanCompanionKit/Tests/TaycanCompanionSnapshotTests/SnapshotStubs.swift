import FeatureCharging
import Foundation
import TaycanCompanionDomain

struct EmptyTripRepository: TripRepository {
    let readAt: Date

    func trips(for id: VehicleID) async throws -> TripReading {
        TripReading(trips: [], readAt: readAt, isFromCache: false)
    }
}

struct ACOnlyChargerRepository: ChargerRepository {
    let base: any ChargerRepository

    func chargerMap() async throws -> ChargerMap {
        let map = try await base.chargerMap()
        return ChargerMap(
            chargers: map.chargers.filter { $0.kind == .ac }, destinations: map.destinations,
            readAt: map.readAt, isFromCache: map.isFromCache)
    }
}

@MainActor
final class SilentActivities: ChargingActivityTracking {
    var areActivitiesEnabled: Bool { true }

    func current(for id: VehicleID) -> ChargingActivitySnapshot? { nil }

    func apply(
        _ plan: ChargingActivityPlan, attributes: ChargingActivityAttributes,
        state: ChargingActivitySnapshot
    ) async {}

    func reconcile(keeping charging: Set<VehicleID>) async {}
}
