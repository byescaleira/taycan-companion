import AppIntents
import Foundation
import TaycanCompanionDomain

struct StopChargingIntent: LiveActivityIntent {
    static let title: LocalizedStringResource = "Stop Charging"
    static let isDiscoverable = false
    static let authenticationPolicy: IntentAuthenticationPolicy = .requiresAuthentication

    @Parameter(title: "Vehicle")
    var vehicleID: String

    init() {}

    init(vehicleID: VehicleID) {
        self.vehicleID = vehicleID.rawValue
    }

    func perform() async throws -> some IntentResult {
        try await ChargingCommands.shared.stop(VehicleID(vehicleID))
        return .result()
    }
}
