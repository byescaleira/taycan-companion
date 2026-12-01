import FeatureCharging
import FeatureCore
import FeatureMap
import FeatureSettings
import FeatureTrips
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
        case .charging:
            ModelHost(
                ChargingModel(
                    repository: session.charging, garage: session.vehicles,
                    activities: TaycanCompanionServices.shared.activities,
                    savedSelection: GarageSelectionStore().selectedID,
                    remember: { GarageSelectionStore().selectedID = $0 },
                    speed: { TaycanCompanionServices.shared.speed })
            ) {
                ChargingScreen()
            }
        case .trips:
            ModelHost(
                TripsModel(
                    repository: session.trips, garage: session.vehicles,
                    savedSelection: GarageSelectionStore().selectedID,
                    remember: { GarageSelectionStore().selectedID = $0 })
            ) {
                TripsScreen()
            }
        case .map:
            ModelHost(
                MapModel(
                    repository: session.chargers, garage: session.vehicles,
                    savedSelection: GarageSelectionStore().selectedID,
                    remember: { GarageSelectionStore().selectedID = $0 })
            ) {
                MapScreen()
            }
        case .settings: SettingsScreen()
        }
    }
}
