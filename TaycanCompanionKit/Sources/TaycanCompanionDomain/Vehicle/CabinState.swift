import Foundation

public struct CabinState: Hashable, Sendable {
    public let temperature: Measurement<UnitTemperature>
    public let isClimateOn: Bool

    public init(temperature: Measurement<UnitTemperature>, isClimateOn: Bool) {
        self.temperature = temperature
        self.isClimateOn = isClimateOn
    }
}
