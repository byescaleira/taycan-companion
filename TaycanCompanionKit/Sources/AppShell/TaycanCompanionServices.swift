import FeatureCharging
import Foundation
import Observation
import TaycanCompanionData
import TaycanCompanionDomain
import TaycanCompanionMock

@MainActor @Observable
public final class TaycanCompanionServices {
    public struct DemoVehicle: Sendable {
        public let id: String
        public let name: String
        public let charger: String
    }

    public static let shared = TaycanCompanionServices()
    public var pendingURL: URL?
    public private(set) var speed: ChargingSpeed = .realTime
    @ObservationIgnored public let bff: MockBFF
    @ObservationIgnored public let vehicles: any VehicleRepository
    @ObservationIgnored public let charging: any ChargingRepository
    @ObservationIgnored public let trips: any TripRepository
    @ObservationIgnored public let chargers: any ChargerRepository
    @ObservationIgnored public let activities: ActivityKitChargingActivities

    private init() {
        #if DEBUG
            let scenario = LaunchScenario(defaults: .standard)
            scenario.clear(
                folders: [
                    ChargingSimulator.applicationSupportFolder,
                    VehicleSnapshotCache.applicationSupportFolder,
                ], selection: GarageSelectionStore(), defaults: .standard)
        #endif
        let bff = MockBFF(charging: .applicationSupport())
        let client = BFFClient(baseURL: bff.baseURL, session: bff.session())
        let cache = VehicleSnapshotCache.applicationSupport()
        self.bff = bff
        vehicles = HTTPVehicleRepository(client: client, cache: cache)
        let charging = HTTPChargingRepository(client: client, cache: cache)
        self.charging = charging
        trips = HTTPTripRepository(client: client, cache: cache)
        chargers = HTTPChargerRepository(client: client, cache: cache)
        activities = ActivityKitChargingActivities()
        ChargingCommands.shared.register { [weak self] id in
            let reading = try await charging.stop(id)
            await self?.finishActivity(for: id, with: reading)
        }
        #if DEBUG
            if let network = scenario.network { setNetwork(network.rawValue) }
            if let speed = scenario.speed { setSpeed(speed.rawValue) }
        #endif
    }

    public func setNetwork(_ rawValue: String) {
        bff.scenario = NetworkScenario(rawValue: rawValue) ?? .normal
    }

    public func setSpeed(_ rawValue: String) {
        let speed = ChargingSpeed(rawValue: rawValue) ?? .realTime
        self.speed = speed
        let bff = bff
        Task { await bff.setSpeed(speed) }
    }

    public func setCharger(_ rawValue: String, for id: String) {
        let charger = ChargerKind(rawValue: rawValue) ?? .unplugged
        let bff = bff
        Task { await bff.setCharger(charger, for: VehicleID(id)) }
    }

    public func demoState() async -> (speed: String, vehicles: [DemoVehicle]) {
        let simulator = bff.charging
        speed = await simulator.speed
        let list = (try? await vehicles.vehicles()) ?? []
        var demo: [DemoVehicle] = []
        for vehicle in list {
            let charger = await simulator.charger(for: vehicle.id) ?? .unplugged
            demo.append(
                DemoVehicle(
                    id: vehicle.id.rawValue, name: vehicle.displayName, charger: charger.rawValue))
        }
        return (speed.rawValue, demo)
    }

    public func reconcileActivities() async {
        let list = (try? await vehicles.vehicles()) ?? []
        var charging: Set<VehicleID> = []
        for vehicle in list {
            if let reading = try? await self.charging.charging(for: vehicle.id),
                !reading.isFromCache, reading.session.phase == .charging
            {
                charging.insert(vehicle.id)
            }
        }
        await activities.reconcile(keeping: charging)
    }

    private func finishActivity(for id: VehicleID, with reading: ChargingReading) async {
        let name = (try? await vehicles.vehicles())?.first { $0.id == id }?.displayName ?? ""
        await activities.apply(
            ChargingActivityPlan.next(current: activities.current(for: id), reading: reading),
            attributes: ChargingActivityAttributes(vehicleID: id, displayName: name),
            state: ChargingActivitySnapshot(reading: reading))
    }
}
