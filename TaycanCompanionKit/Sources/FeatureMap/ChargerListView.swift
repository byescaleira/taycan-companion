import SwiftUI
import TaycanCompanionDesignSystem
import TaycanCompanionDomain

struct ChargerListView: View {
    @Environment(MapModel.self) private var model

    var body: some View {
        if model.map == nil, model.phase == .loading {
            AdaptiveList {
                ChargerRowsSection(rows: Self.placeholder, footer: "")
            }
            .redacted(reason: .placeholder)
            .disabled(true)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(Text("Loading chargers"))
        } else {
            AdaptiveList {
                ChargerRowsSection(rows: model.rows, footer: model.listFooter)
            }
        }
    }

    static let placeholder = (1...3).map {
        ChargerRow(
            id: ChargerID("placeholder-\($0)"), name: "Sample Charger",
            detail: "Fast (DC) · 000 kW",
            spots: "0 of 0 free", hasSpots: true, symbol: "bolt.fill", isFast: true,
            accessibilityLabel: "")
    }
}

private struct ChargerRowsSection: View {
    @Environment(MapModel.self) private var model
    let rows: [ChargerRow]
    let footer: String

    var body: some View {
        Section {
            ForEach(rows) { row in
                Button {
                    model.selectedChargerID = row.id
                } label: {
                    ChargerRowView(row: row)
                }
                .buttonStyle(.plain)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(row.accessibilityLabel)
                .accessibilityAddTraits(.isButton)
            }
        } header: {
            Text("Nearby chargers").sectionTitle()
        } footer: {
            VStack(alignment: .leading, spacing: .spaceS) {
                Text(footer)
                if model.filter == .fastDC, model.rows.isEmpty, model.map != nil {
                    Button("All") { model.showAll() }
                        .font(.footnote.weight(.semibold))
                        .buttonStyle(.borderless)
                }
            }
        }
    }
}

private struct ChargerRowView: View {
    let row: ChargerRow

    var body: some View {
        HStack(spacing: .spaceM) {
            Image(systemName: row.symbol)
                .foregroundStyle(row.isFast ? Color.conceptSuccess : Color.conceptInfo)
                .frame(width: .badgeS)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: .space2XS) {
                Text(row.name)
                    .font(.headline)
                Text(row.detail)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                Text(row.spots)
                    .font(.footnote)
                    .foregroundStyle(row.hasSpots ? Color.secondary : Color.conceptWarning)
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
