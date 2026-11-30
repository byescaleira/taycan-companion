import FeatureCore
import Foundation
import Observation
import TaycanCompanionDomain

@MainActor @Observable
public final class MapModel {
    public enum Phase: Equatable, Sendable {
        case loading, ready
        case failed(TaycanCompanionError)
    }

    public enum Filter: String, CaseIterable, Sendable {
        case all, fastDC
    }

    public enum Layout: String, CaseIterable, Sendable {
        case map, list
    }

    public private(set) var vehicles: [Vehicle] = []
    public private(set) var selectedID: VehicleID?
    public private(set) var map: ChargerMap?
    public private(set) var status: VehicleReading?
    public private(set) var phase: Phase = .loading
    public private(set) var refreshError: TaycanCompanionError?
    public private(set) var isRefreshing = false
    public var filter: Filter = .all
    public var layout: Layout = .map
    public var selectedChargerID: ChargerID?
    public var isChoosingDestination = false
    public var destinationID: DestinationID?
    @ObservationIgnored let now: () -> Date
    @ObservationIgnored let calendar: Calendar
    @ObservationIgnored let locale: () -> Locale
    @ObservationIgnored private let repository: any ChargerRepository
    @ObservationIgnored private let garage: any VehicleRepository
    @ObservationIgnored private let savedSelection: VehicleID?
    @ObservationIgnored private let remember: (VehicleID) -> Void

    public init(
        repository: any ChargerRepository, garage: any VehicleRepository,
        savedSelection: VehicleID?, remember: @escaping (VehicleID) -> Void,
        now: @escaping () -> Date = { Date() }, calendar: Calendar = .current,
        locale: @escaping () -> Locale = { .app }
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

    public var isOffline: Bool { map?.isFromCache ?? false }

    public var origin: Coordinate? { status?.status.location?.coordinate }

    public var chargers: [PublicCharger] {
        guard let map else { return [] }
        let kind: PublicChargerKind? = filter == .fastDC ? .fastDC : nil
        guard let origin else {
            return map.chargers.filter { kind == nil || $0.kind == kind }.sorted {
                $0.name < $1.name
            }
        }
        return map.nearest(to: origin, kind: kind)
    }

    public var selectedCharger: PublicCharger? {
        map?.chargers.first { $0.id == selectedChargerID }
    }

    public var destination: Destination? {
        map?.destinations.first { $0.id == destinationID }
    }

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
        status = nil
        remember(id)
    }

    public func openReach() {
        destinationID = nil
        isChoosingDestination = true
    }

    public func choose(_ id: DestinationID) {
        destinationID = id
    }

    public func clearDestination() {
        destinationID = nil
    }

    public var filterSubtitle: String {
        filter == .fastDC ? Self.filterTitle(.fastDC) : ""
    }

    public func showAll() {
        filter = .all
    }

    private func read() async {
        guard let id = selectedID else { return }
        if map == nil { phase = .loading } else { isRefreshing = true }
        defer { isRefreshing = false }
        async let statusRead: Void = readStatus(for: id)
        do {
            let result = try await repository.chargerMap()
            map = result
            phase = .ready
            refreshError = nil
            if result.isFromCache { layout = .list }
        } catch is CancellationError {
        } catch {
            if map == nil {
                phase = .failed(Self.typed(error))
            } else {
                refreshError = Self.typed(error)
            }
        }
        await statusRead
    }

    private func readStatus(for id: VehicleID) async {
        do {
            let reading = try await garage.status(for: id)
            guard id == selectedID, reading.status.vehicleID == id else { return }
            status = reading
        } catch {
            guard id == selectedID else { return }
            status = nil
        }
    }

    static func typed(_ error: any Error) -> TaycanCompanionError {
        error as? TaycanCompanionError ?? .unexpected
    }
}
