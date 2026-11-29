import FeatureCore
import Foundation
import Observation
import TaycanCompanionDomain

@MainActor @Observable
public final class ChargingModel {
    public enum Phase: Equatable, Sendable {
        case loading, ready
        case failed(TaycanCompanionError)
    }

    static let scheduleWindow: TimeInterval = 10 * 60

    public private(set) var vehicles: [Vehicle] = []
    public private(set) var selectedID: VehicleID?
    public private(set) var reading: ChargingReading?
    public private(set) var phase: Phase = .loading
    public private(set) var refreshError: TaycanCompanionError?
    public private(set) var commandError: TaycanCompanionError?
    public private(set) var scheduleError: TaycanCompanionError?
    public private(set) var isRefreshing = false
    public private(set) var isSending = false
    public private(set) var activitiesEnabled = true
    public var isEditingSchedule = false
    @ObservationIgnored let now: () -> Date
    @ObservationIgnored let calendar: Calendar
    @ObservationIgnored let locale: () -> Locale
    @ObservationIgnored let speed: () -> ChargingSpeed
    @ObservationIgnored private let repository: any ChargingRepository
    @ObservationIgnored private let garage: any VehicleRepository
    @ObservationIgnored private let activities: any ChargingActivityTracking
    @ObservationIgnored private let savedSelection: VehicleID?
    @ObservationIgnored private let remember: (VehicleID) -> Void
    @ObservationIgnored private let pollInterval: Duration

    public init(
        repository: any ChargingRepository, garage: any VehicleRepository,
        activities: any ChargingActivityTracking, savedSelection: VehicleID?,
        remember: @escaping (VehicleID) -> Void,
        speed: @escaping () -> ChargingSpeed = { .realTime },
        now: @escaping () -> Date = { Date() }, calendar: Calendar = .current,
        locale: @escaping () -> Locale = { .app }, pollInterval: Duration = .seconds(10)
    ) {
        self.repository = repository
        self.garage = garage
        self.activities = activities
        self.savedSelection = savedSelection
        self.remember = remember
        self.speed = speed
        self.now = now
        self.calendar = calendar
        self.locale = locale
        self.pollInterval = pollInterval
    }

    public var selectedVehicle: Vehicle? {
        vehicles.first { $0.id == selectedID }
    }

    public var isOffline: Bool { reading?.isFromCache ?? false }

    public func load() async {
        activitiesEnabled = activities.areActivitiesEnabled
        if vehicles.isEmpty {
            do {
                vehicles = try await garage.vehicles()
            } catch is CancellationError {
                return
            } catch {
                phase = .failed(Self.typed(error))
                return
            }
            selectedID = (vehicles.first { $0.id == savedSelection } ?? vehicles.first)?.id
        }
        await read()
    }

    public func refresh() async {
        if vehicles.isEmpty { await load() } else { await read() }
    }

    public func select(_ id: VehicleID) {
        guard id != selectedID, vehicles.contains(where: { $0.id == id }) else { return }
        selectedID = id
        reading = nil
        refreshError = nil
        commandError = nil
        isRefreshing = false
        isSending = false
        phase = .loading
        remember(id)
    }

    public func start() async {
        await command { try await self.repository.start($0) }
    }

    public func stop() async {
        await command { try await self.repository.stop($0) }
    }

    public func save(_ settings: ChargingSettings) async -> Bool {
        guard let id = selectedID, !isSending, !isOffline else { return false }
        isSending = true
        defer { isSending = false }
        do {
            let result = try await repository.save(settings, for: id)
            scheduleError = nil
            await publish(result, for: id)
            return true
        } catch is CancellationError {
            return false
        } catch {
            scheduleError = Self.typed(error)
            return false
        }
    }

    public func clearScheduleError() {
        scheduleError = nil
    }

    public func poll() async {
        while !Task.isCancelled {
            do {
                try await Task.sleep(for: pollInterval)
            } catch {
                return
            }
            if shouldPoll { await read() }
        }
    }

    var shouldPoll: Bool {
        guard let session = reading?.session else { return false }
        switch session.phase {
        case .charging: return true
        case .scheduled:
            guard let startsAt = estimate()?.startsAt else { return false }
            return startsAt.timeIntervalSince(now()) <= Self.scheduleWindow
        case .idle, .completed, .interrupted: return false
        }
    }

    private func command(_ action: @escaping (VehicleID) async throws -> ChargingReading) async {
        guard let id = selectedID, !isSending, !isOffline else { return }
        isSending = true
        defer { isSending = false }
        do {
            let result = try await action(id)
            commandError = nil
            await publish(result, for: id)
        } catch is CancellationError {
        } catch {
            guard id == selectedID else { return }
            commandError = Self.typed(error)
            await read()
        }
    }

    private func read() async {
        guard let id = selectedID else { return }
        if reading == nil { phase = .loading } else { isRefreshing = true }
        do {
            let result = try await repository.charging(for: id)
            await publish(result, for: id)
            refreshError = nil
        } catch is CancellationError {
        } catch {
            guard id == selectedID else { return }
            if reading == nil {
                phase = .failed(Self.typed(error))
            } else {
                refreshError = Self.typed(error)
            }
        }
        if id == selectedID { isRefreshing = false }
    }

    private func publish(_ result: ChargingReading, for id: VehicleID) async {
        guard id == selectedID, result.session.vehicleID == id else { return }
        reading = result
        phase = .ready
        activitiesEnabled = activities.areActivitiesEnabled
        guard let vehicle = selectedVehicle else { return }
        let plan = ChargingActivityPlan.next(current: activities.current(for: id), reading: result)
        await activities.apply(
            plan,
            attributes: ChargingActivityAttributes(vehicleID: id, displayName: vehicle.displayName),
            state: ChargingActivitySnapshot(reading: result))
    }

    static func typed(_ error: any Error) -> TaycanCompanionError {
        error as? TaycanCompanionError ?? .unexpected
    }
}
