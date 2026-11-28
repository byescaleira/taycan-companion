import FeatureCore
import SwiftUI
import TaycanCompanionDomain

@MainActor
public struct TaycanCompanionWindow {
    public let session: SessionModel
    public let navigation: TaycanCompanionNavigation

    public init(vehicles: any VehicleRepository) {
        session = SessionModel(vehicles: vehicles)
        navigation = TaycanCompanionNavigation()
    }
}

extension View {
    public func taycanCompanionWindow(_ window: TaycanCompanionWindow) -> some View {
        environment(window.session)
            .environment(window.navigation)
    }
}
