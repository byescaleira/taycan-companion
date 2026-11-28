import FeatureCore
import Foundation
import Observation
import TaycanCompanionDomain

@MainActor @Observable
public final class VehicleModel {
    public enum Phase: Equatable, Sendable {
        case loading, ready
        case failed(TaycanCompanionError)
    }

    public private(set) var vehicles: [Vehicle] = []
    public private(set) var selectedID: VehicleID?
    public private(set) var reading: VehicleReading?
    public private(set) var phase: Phase = .loading
    public private(set) var refreshError: TaycanCompanionError?
    public private(set) var isRefreshing = false
    @ObservationIgnored let locale: () -> Locale
    @ObservationIgnored private let repository: any VehicleRepository
    @ObservationIgnored private let savedSelection: VehicleID?
    @ObservationIgnored private let remember: (VehicleID) -> Void

    public init(
        repository: any VehicleRepository, savedSelection: VehicleID?,
        remember: @escaping (VehicleID) -> Void, locale: @escaping () -> Locale = { .app }
    ) {
        self.repository = repository
        self.savedSelection = savedSelection
        self.remember = remember
        self.locale = locale
    }

    public var selectedVehicle: Vehicle? {
        vehicles.first { $0.id == selectedID }
    }

    public func load() async {
        if vehicles.isEmpty {
            do {
                vehicles = try await repository.vehicles()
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

    private func read() async {
        guard let id = selectedID else { return }
        if reading == nil { phase = .loading } else { isRefreshing = true }
        do {
            let result = try await repository.status(for: id)
            guard id == selectedID, result.status.vehicleID == id else { return }
            reading = result
            refreshError = nil
            phase = .ready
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
        error as? TaycanCompanionError ?? .server(statusCode: 0)
    }
}
