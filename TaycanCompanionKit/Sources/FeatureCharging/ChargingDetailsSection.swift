import FeatureCore
import SwiftUI
import TaycanCompanionDesignSystem

struct ChargingDetailsSection: View {
    let rows: [ChargingDisplay.Row]

    var body: some View {
        Section {
            ForEach(rows) { ChargingRowView(row: $0) }
        } header: {
            Text("Details").sectionTitle()
        } footer: {
            Text("Sample charging from a simulated connection to the car.")
        }
    }
}

struct ChargingRowView: View {
    let row: ChargingDisplay.Row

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

struct ChargingScheduleRow: View {
    @Environment(ChargingModel.self) private var model

    var body: some View {
        Section {
            Button {
                model.clearScheduleError()
                model.isEditingSchedule = true
            } label: {
                AdaptiveRow(spacing: .spaceM) {
                    Label {
                        Text("Schedule")
                    } icon: {
                        Image(systemName: "clock")
                            .foregroundStyle(Color.conceptContrastMedium)
                            .accessibilityHidden(true)
                    }
                    Spacer(minLength: .spaceS)
                    Text(model.scheduleSummary)
                        .foregroundStyle(.secondary)
                }
            }
            .tint(.primary)
        } footer: {
            if let footer = model.scheduleFooter {
                Text(footer)
            }
        }
    }
}
