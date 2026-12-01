import Foundation
import TaycanCompanionDomain

public struct ScheduleDraft: Equatable, Sendable {
    public var departure: Date
    public var limit: Int

    public init(departure: Date, limit: Int) {
        self.departure = departure
        self.limit = limit
    }
}

extension ChargingModel {
    public var hasSchedule: Bool { reading?.settings.activeDeparture != nil }

    public var scheduleSummary: String {
        guard let reading, let departure = reading.settings.activeDeparture else {
            return String(appLocalized: "Off")
        }
        let leaving = departure.nextDeparture(after: now(), calendar: calendar)
        return String(
            appLocalized: "Ready by \(time(leaving)) · \(reading.settings.limit.percent)%")
    }

    public var scheduleFooter: String? {
        guard !hasSchedule else { return nil }
        let example = DepartureSchedule.default.nextDeparture(after: now(), calendar: calendar)
        return String(
            appLocalized:
                "Set a departure time and the car is ready when you leave. For example, ready by \(time(example))."
        )
    }

    public func makeDraft() -> ScheduleDraft {
        let schedule = reading?.settings.activeDeparture ?? .default
        let departure = schedule.nextDeparture(after: now(), calendar: calendar)
        return ScheduleDraft(
            departure: departure,
            limit: reading?.settings.limit.percent ?? ChargeLimit.default.percent)
    }

    public func schedule(from draft: ScheduleDraft) -> DepartureSchedule {
        let parts = calendar.dateComponents([.hour, .minute], from: draft.departure)
        return DepartureSchedule(hour: parts.hour ?? 7, minute: parts.minute ?? 30, isEnabled: true)
    }

    func draftEstimate(_ draft: ScheduleDraft) -> ChargingEstimate? {
        guard let reading, let vehicle = selectedVehicle else { return nil }
        return ChargingEstimate.make(
            percent: reading.session.charge.percent, limit: ChargeLimit(percent: draft.limit),
            charger: reading.session.charger, departure: schedule(from: draft), spec: vehicle.spec,
            now: now(), calendar: calendar, speed: speed())
    }

    public func estimateText(for draft: ScheduleDraft) -> String {
        guard let estimate = draftEstimate(draft), let departure = estimate.departure,
            let startsAt = estimate.startsAt
        else { return String(appLocalized: "Unavailable") }
        return String(appLocalized: "Starts at \(time(startsAt)) · Ready by \(time(departure))")
    }

    public func warning(for draft: ScheduleDraft) -> String? {
        guard let estimate = draftEstimate(draft),
            let expected = estimate.expectedPercentAtDeparture,
            let departure = estimate.departure
        else { return nil }
        return String(
            appLocalized:
                "Can't reach \(draft.limit)% by \(time(departure)). Expected \(expected)%.")
    }

    public var scheduleSaveBlocker: String? {
        isOffline
            ? String(appLocalized: "You're offline. The schedule can't be saved right now.") : nil
    }

    public var scheduleErrorText: String? {
        scheduleError.map { error in
            switch error {
            case .invalidLimit, .timeout: error.errorDescription ?? ""
            default: String(appLocalized: "Couldn't save the schedule. Try again.")
            }
        }
    }

    public func saveSchedule(_ draft: ScheduleDraft) async -> Bool {
        await save(
            ChargingSettings(
                limit: ChargeLimit(percent: draft.limit), departure: schedule(from: draft)))
    }

    public func removeSchedule() async -> Bool {
        let limit = reading?.settings.limit ?? .default
        return await save(ChargingSettings(limit: limit, departure: nil))
    }
}
