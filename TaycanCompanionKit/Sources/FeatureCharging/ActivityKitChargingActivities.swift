import ActivityKit
import Foundation
import TaycanCompanionDomain

@MainActor
public final class ActivityKitChargingActivities: ChargingActivityTracking {
    static let staleAfter: TimeInterval = 10 * 60

    public init() {}

    public var areActivitiesEnabled: Bool {
        ActivityAuthorizationInfo().areActivitiesEnabled
    }

    public func current(for id: VehicleID) -> ChargingActivitySnapshot? {
        activity(for: id)?.content.state
    }

    public func apply(
        _ plan: ChargingActivityPlan, attributes: ChargingActivityAttributes,
        state: ChargingActivitySnapshot
    ) async {
        let content = ActivityContent(
            state: state, staleDate: state.updateDate.addingTimeInterval(Self.staleAfter))
        switch plan {
        case .keep:
            return
        case .start:
            guard areActivitiesEnabled, activity(for: attributes.vehicleID) == nil else { return }
            _ = try? Activity.request(attributes: attributes, content: content, pushType: nil)
        case .update:
            await Self.update(attributes.vehicleID, content)
        case .end:
            await Self.end(attributes.vehicleID, ActivityContent(state: state, staleDate: nil))
        }
    }

    public func reconcile(keeping charging: Set<VehicleID>) async {
        await Self.endAll(except: charging)
    }

    nonisolated private static func update(
        _ id: VehicleID, _ content: ActivityContent<ChargingActivitySnapshot>
    ) async {
        await Activity<ChargingActivityAttributes>.activities
            .first { $0.attributes.vehicleID == id }?
            .update(content)
    }

    nonisolated private static func end(
        _ id: VehicleID, _ content: ActivityContent<ChargingActivitySnapshot>
    ) async {
        await Activity<ChargingActivityAttributes>.activities
            .first { $0.attributes.vehicleID == id }?
            .end(content, dismissalPolicy: .default)
    }

    nonisolated private static func endAll(except charging: Set<VehicleID>) async {
        for activity in Activity<ChargingActivityAttributes>.activities
        where !charging.contains(activity.attributes.vehicleID) {
            await activity.end(nil, dismissalPolicy: .immediate)
        }
    }

    private func activity(for id: VehicleID) -> Activity<ChargingActivityAttributes>? {
        Activity<ChargingActivityAttributes>.activities.first { $0.attributes.vehicleID == id }
    }
}
