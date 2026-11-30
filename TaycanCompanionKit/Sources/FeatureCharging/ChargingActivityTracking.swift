import Foundation
import TaycanCompanionDomain

@MainActor
public protocol ChargingActivityTracking: AnyObject {
    var areActivitiesEnabled: Bool { get }
    func current(for id: VehicleID) -> ChargingActivitySnapshot?
    func apply(
        _ plan: ChargingActivityPlan, attributes: ChargingActivityAttributes,
        state: ChargingActivitySnapshot) async
    func reconcile(keeping charging: Set<VehicleID>) async
}
