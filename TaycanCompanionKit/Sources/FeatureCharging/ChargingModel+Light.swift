import FeatureCore
import Foundation
import TaycanCompanionDomain

extension ChargingModel {
    public var chargeLight: ChargeLight {
        guard let reading else { return .off }
        let session = reading.session
        let plug: PlugState =
            session.phase == .charging ? .charging : session.isPlugged ? .pluggedIn : .unplugged
        return ChargeLight.make(plug: plug, phase: session.phase, isStale: reading.isFromCache)
    }

    public var paint: PaintColor { selectedVehicle?.paint ?? .neutral }

    public var limitFraction: Double? {
        reading.map { Double($0.settings.limit.percent) / 100 }
    }
}
