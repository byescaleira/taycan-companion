#if canImport(ActivityKit)
    import ActivityKit
    import Foundation

    public struct ChargingActivityAttributes: ActivityAttributes {
        public typealias ContentState = ChargingActivitySnapshot

        public let vehicleID: VehicleID
        public let displayName: String

        public init(vehicleID: VehicleID, displayName: String) {
            self.vehicleID = vehicleID
            self.displayName = displayName
        }
    }
#endif
