#if canImport(ActivityKit)
    import AppIntents
    import Foundation

    public struct StopChargingIntent: LiveActivityIntent {
        public static let title: LocalizedStringResource = "Stop Charging"
        public static let isDiscoverable = false

        @Parameter(title: "Vehicle")
        public var vehicleID: String

        public init() {}

        public init(vehicleID: VehicleID) {
            self.vehicleID = vehicleID.rawValue
        }

        public func perform() async throws -> some IntentResult {
            try await ChargingCommands.shared.stop(VehicleID(vehicleID))
            return .result()
        }
    }
#endif
