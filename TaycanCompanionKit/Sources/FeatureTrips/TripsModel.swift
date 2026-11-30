import FeatureCore
import Foundation
import Observation
import TaycanCompanionDomain

@MainActor @Observable
public final class TripsModel {
    public enum Phase: Equatable, Sendable {
        case loading, ready
        case failed(TaycanCompanionError)
    }

    public private(set) var vehicles: [Vehicle] = []
    public private(set) var selectedID: VehicleID?
    public private(set) var reading: TripReading?
    public private(set) var phase: Phase = .loading
    public private(set) var refreshError: TaycanCompanionError?
    public private(set) var isRefreshing = false
    @ObservationIgnored let now: () -> Date
    @ObservationIgnored let calendar: Calendar
    @ObservationIgnored let locale: () -> Locale
    @ObservationIgnored private let repository: any TripRepository
    @ObservationIgnored private let garage: any VehicleRepository
    @ObservationIgnored private let savedSelection: VehicleID?
    @ObservationIgnored private let remember: (VehicleID) -> Void

    public init(
        repository: any TripRepository, garage: any VehicleRepository, savedSelection: VehicleID?,
        remember: @escaping (VehicleID) -> Void, now: @escaping () -> Date = { Date() },
        calendar: Calendar = .current, locale: @escaping () -> Locale = { .app }
    ) {
        self.repository = repository
        self.garage = garage
        self.savedSelection = savedSelection
        self.remember = remember
        self.now = now
        self.calendar = calendar
        self.locale = locale
    }

    public var selectedVehicle: Vehicle? {
        vehicles.first { $0.id == selectedID }
    }

    public var isOffline: Bool { reading?.isFromCache ?? false }

    public var trips: [Trip] {
        guard let reading else { return [] }
        let start = calendar.date(byAdding: .day, value: -TripsModel.periodDays, to: now()) ?? now()
        return reading.trips.filter { $0.startedAt >= start }
    }

    static let periodDays = 30

    public func load() async {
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
        isRefreshing = false
        phase = .loading
        remember(id)
    }

    public func route(for trip: Trip) -> Route {
        .trip(trip, cachedAt: isOffline ? reading?.readAt : nil)
    }

    private func read() async {
        guard let id = selectedID else { return }
        if reading == nil { phase = .loading } else { isRefreshing = true }
        do {
            let result = try await repository.trips(for: id)
            guard id == selectedID, result.trips.allSatisfy({ $0.vehicleID == id }) else { return }
            reading = result
            phase = .ready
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

    static func typed(_ error: any Error) -> TaycanCompanionError {
        error as? TaycanCompanionError ?? .unexpected
    }
}
