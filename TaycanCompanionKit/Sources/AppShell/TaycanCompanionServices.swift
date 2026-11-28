import Foundation
import Observation
import TaycanCompanionData
import TaycanCompanionDomain
import TaycanCompanionMock

@MainActor @Observable
public final class TaycanCompanionServices {
    public static let shared = TaycanCompanionServices()
    public var pendingURL: URL?
    @ObservationIgnored public let bff = MockBFF()

    private init() {}

    public var vehicles: any VehicleRepository {
        HTTPVehicleRepository(
            baseURL: bff.baseURL, session: bff.session(), cache: .applicationSupport())
    }

    public func setNetwork(_ rawValue: String) {
        bff.scenario = NetworkScenario(rawValue: rawValue) ?? .normal
    }
}
