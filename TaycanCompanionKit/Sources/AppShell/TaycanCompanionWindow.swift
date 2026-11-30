import FeatureCore
import SwiftUI
import TaycanCompanionDomain

@MainActor
public struct TaycanCompanionWindow {
    public let session: SessionModel
    public let navigation: TaycanCompanionNavigation

    public init(vehicles: any VehicleRepository, charging: any ChargingRepository) {
        session = SessionModel(vehicles: vehicles, charging: charging)
        navigation = TaycanCompanionNavigation()
    }
}

extension View {
    public func taycanCompanionWindow(_ window: TaycanCompanionWindow) -> some View {
        environment(window.session)
            .environment(window.navigation)
    }
}
