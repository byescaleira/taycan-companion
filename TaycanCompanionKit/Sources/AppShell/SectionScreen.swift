import FeatureCore
import FeatureSettings
import FeatureVehicle
import SwiftUI
import TaycanCompanionData

struct SectionScreen: View {
    @Environment(SessionModel.self) private var session
    let section: AppSection

    @ViewBuilder var body: some View {
        switch section {
        case .vehicle:
            ModelHost(
                VehicleModel(
                    repository: session.vehicles,
                    savedSelection: GarageSelectionStore().selectedID,
                    remember: { GarageSelectionStore().selectedID = $0 })
            ) {
                VehicleScreen()
            }
        case .settings: SettingsScreen()
        }
    }
}
