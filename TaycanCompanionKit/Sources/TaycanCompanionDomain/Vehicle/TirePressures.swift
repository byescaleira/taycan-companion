import Foundation

public struct TirePressures: Hashable, Sendable {
    public enum Position: String, CaseIterable, Sendable {
        case frontLeft, frontRight, rearLeft, rearRight
    }

    public let frontLeft: Measurement<UnitPressure>?
    public let frontRight: Measurement<UnitPressure>?
    public let rearLeft: Measurement<UnitPressure>?
    public let rearRight: Measurement<UnitPressure>?

    public init(
        frontLeft: Measurement<UnitPressure>?, frontRight: Measurement<UnitPressure>?,
        rearLeft: Measurement<UnitPressure>?, rearRight: Measurement<UnitPressure>?
    ) {
        self.frontLeft = frontLeft
        self.frontRight = frontRight
        self.rearLeft = rearLeft
        self.rearRight = rearRight
    }

    public subscript(position: Position) -> Measurement<UnitPressure>? {
        switch position {
        case .frontLeft: frontLeft
        case .frontRight: frontRight
        case .rearLeft: rearLeft
        case .rearRight: rearRight
        }
    }
}
