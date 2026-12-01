import SwiftUI
import TaycanCompanionDesignSystem
import TaycanCompanionDomain

struct ReachSheet: View {
    @Environment(MapModel.self) private var model
    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        NavigationStack {
            ReachDestinations()
                .navigationTitle("Can I make it?")
                .navigationBarTitleDisplayMode(.inline)
                .navigationDestination(for: DestinationID.self) { id in
                    ReachResultView(id: id)
                }
                .navigationDestination(for: ChargerID.self) { id in
                    ChargerDetail(id: id)
                }
                .toolbar {
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Done") { dismiss() }
                    }
                }
        }
        .presentationDetents(dynamicTypeSize.isAccessibilitySize ? [.large] : [.medium, .large])
    }
}

private struct ReachDestinations: View {
    @Environment(MapModel.self) private var model

    var body: some View {
        if model.map == nil, model.phase == .loading {
            AdaptiveList {
                Section {
                    ForEach(0..<3, id: \.self) { _ in Text(verbatim: "Sample · 000 km") }
                }
            }
            .redacted(reason: .placeholder)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(Text("Loading chargers"))
        } else if model.map == nil {
            MapFailureView()
        } else if model.destinationRows.isEmpty {
            ContentUnavailableView("No sample destinations", systemImage: "mappin.slash")
        } else {
            AdaptiveList {
                Section {
                    ForEach(model.destinationRows) { row in
                        NavigationLink(value: row.id) {
                            Text(row.title)
                        }
                    }
                } footer: {
                    Text("Sample destinations and road distances for this demo.")
                    if let footer = model.cacheFooter { Text(footer) }
                }
            }
        }
    }
}
