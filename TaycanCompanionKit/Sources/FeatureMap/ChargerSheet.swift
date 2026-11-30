import MapKit
import SwiftUI
import TaycanCompanionDesignSystem
import TaycanCompanionDomain

struct ChargerSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    let id: ChargerID

    var body: some View {
        NavigationStack {
            ChargerDetail(id: id)
                .toolbar {
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Done") { dismiss() }
                    }
                }
        }
        .presentationDetents(dynamicTypeSize.isAccessibilitySize ? [.large] : [.medium, .large])
    }
}

struct ChargerDetail: View {
    @Environment(MapModel.self) private var model
    let id: ChargerID

    var body: some View {
        if let charger = model.map?.chargers.first(where: { $0.id == id }) {
            let display = model.sheet(for: charger)
            AdaptiveList {
                Section {
                    Chip(
                        display.kind, color: display.isFast ? .conceptSuccess : .conceptInfo,
                        symbol: display.isFast ? "bolt.fill" : "powerplug"
                    )
                    .listRowBackground(Color.clear)
                    ForEach(display.lines) { line in
                        AdaptiveRow(spacing: .spaceM) {
                            Label {
                                Text(line.title)
                            } icon: {
                                Image(systemName: line.symbol)
                                    .foregroundStyle(Color.conceptContrastMedium)
                                    .accessibilityHidden(true)
                            }
                            Spacer(minLength: .spaceS)
                            Text(line.value)
                                .foregroundStyle(
                                    line.isAvailable ? Color.secondary : Color.conceptWarning)
                        }
                        .accessibilityElement(children: .combine)
                    }
                } footer: {
                    Text(display.footer)
                }
                Section {
                    Button("Open in Maps", systemImage: "arrow.up.right.square") {
                        open(charger)
                    }
                }
            }
            .navigationTitle(display.name)
            .navigationBarTitleDisplayMode(.inline)
        } else {
            ContentUnavailableView("Charger unavailable", systemImage: "bolt.slash")
        }
    }

    private func open(_ charger: PublicCharger) {
        let location = CLLocation(
            latitude: charger.coordinate.latitude, longitude: charger.coordinate.longitude)
        let item = MKMapItem(location: location, address: nil)
        item.name = charger.name
        item.openInMaps()
    }
}
