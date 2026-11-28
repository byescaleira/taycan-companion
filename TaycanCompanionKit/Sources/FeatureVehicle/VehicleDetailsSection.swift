import SwiftUI
import TaycanCompanionDesignSystem

struct VehicleDetailsSection: View {
    let rows: [VehicleDisplay.Row]

    var body: some View {
        Section {
            ForEach(rows) { VehicleRowView(row: $0) }
        } header: {
            Text("Details").sectionTitle()
        } footer: {
            Text("Sample data from a simulated connection to the car.")
        }
    }
}

struct VehicleRowView: View {
    let row: VehicleDisplay.Row

    var body: some View {
        AdaptiveRow(spacing: .spaceM) {
            Label {
                Text(row.title)
            } icon: {
                Image(systemName: row.symbol)
                    .foregroundStyle(Color.conceptContrastMedium)
                    .accessibilityHidden(true)
            }
            Spacer(minLength: .spaceS)
            Text(row.value)
                .foregroundStyle(row.isAvailable ? Color.secondary : Color.conceptWarning)
        }
        .accessibilityElement(children: .combine)
    }
}
