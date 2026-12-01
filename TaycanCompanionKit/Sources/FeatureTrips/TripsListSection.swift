import FeatureCore
import SwiftUI
import TaycanCompanionDesignSystem

struct TripsListSection: View {
    @Environment(TripsModel.self) private var model
    @Environment(\.open) private var open
    let rows: [TripsDisplay.Row]

    var body: some View {
        Section {
            ForEach(rows) { row in
                Button {
                    if let trip = model.trips.first(where: { $0.id == row.id }) {
                        open(model.route(for: trip), in: .trips)
                    }
                } label: {
                    TripRowView(row: row)
                }
                .buttonStyle(.plain)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(row.accessibilityLabel)
                .accessibilityAddTraits(.isButton)
            }
        } header: {
            Text("Recent trips").sectionTitle()
        } footer: {
            Text("Sample trips from a simulated connection to the car.")
        }
    }
}

private struct TripRowView: View {
    let row: TripsDisplay.Row

    var body: some View {
        HStack(spacing: .spaceM) {
            VStack(alignment: .leading, spacing: .space2XS) {
                Text(row.title)
                    .font(.headline)
                Text(row.date)
                    .font(.footnote)
                    .foregroundStyle(.companion)
                Text(row.detail)
                    .foregroundStyle(
                        row.consumption == nil ? Color.conceptWarning : Color.companion)
            }
            Spacer(minLength: .spaceS)
            Image(systemName: "chevron.forward")
                .font(.footnote.weight(.semibold))
                .foregroundStyle(.tertiary)
                .accessibilityHidden(true)
        }
        .contentShape(.rect)
    }
}
