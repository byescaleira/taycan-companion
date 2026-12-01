import FeatureCore
import Foundation
import TaycanCompanionDomain

extension VehicleModel {
    public var chargeLight: ChargeLight {
        guard let reading else { return .off }
        return ChargeLight.make(plug: reading.status.plug, phase: nil, isStale: reading.isFromCache)
    }

    public var paint: PaintColor { selectedVehicle?.paint ?? .neutral }
}
