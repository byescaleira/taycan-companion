import Foundation

public struct ChargingReading: Hashable, Sendable {
    public let session: ChargingSession
    public let settings: ChargingSettings
    public let isFromCache: Bool

    public init(session: ChargingSession, settings: ChargingSettings, isFromCache: Bool) {
        self.session = session
        self.settings = settings
        self.isFromCache = isFromCache
    }
}
