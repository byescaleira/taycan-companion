import SwiftUI
import TaycanCompanionDesignSystem

struct VehicleTiresSection: View {
    let rows: [VehicleDisplay.Row]

    var body: some View {
        Section {
            ForEach(rows) { VehicleRowView(row: $0) }
        } header: {
            Text("Tires").sectionTitle()
        } footer: {
            Text("Pressure as last reported by the car.")
        }
    }
}
