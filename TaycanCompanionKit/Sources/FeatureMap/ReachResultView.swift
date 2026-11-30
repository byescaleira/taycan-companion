import SwiftUI
import TaycanCompanionDesignSystem
import TaycanCompanionDomain

struct ReachResultView: View {
    @Environment(MapModel.self) private var model
    let id: DestinationID

    var body: some View {
        content
            .onAppear { model.choose(id) }
    }

    @ViewBuilder private var content: some View {
        if let display = model.reach(for: id) {
            AdaptiveList {
                Section {
                    VStack(alignment: .leading, spacing: .spaceS) {
                        Label(display.verdict, systemImage: display.symbol)
                            .font(.title2.weight(.semibold))
                            .foregroundStyle(Self.color(display.tone))
                        Text(display.detail)
                            .foregroundStyle(.secondary)
                    }
                    .padding(.vertical, .spaceS)
                    .accessibilityElement(children: .combine)
                    if display.offersTryAgain {
                        Button("Try Again") { Task { await model.refresh() } }
                            .disabled(model.isRefreshing)
                    }
                } header: {
                    Text(display.destination).sectionTitle()
                } footer: {
                    VStack(alignment: .leading, spacing: .spaceS) {
                        Text(display.footer)
                        if let label = display.cacheLabel { Text(label) }
                    }
                }
                if let stop = display.stop {
                    Section {
                        NavigationLink(value: stop.chargerID) {
                            VStack(alignment: .leading, spacing: .space2XS) {
                                Text(stop.title).font(.headline)
                                Text(stop.arrival).foregroundStyle(.secondary)
                                Text(stop.charge).foregroundStyle(.secondary)
                            }
                            .accessibilityElement(children: .combine)
                        }
                    } header: {
                        Text("Charging stop").sectionTitle()
                    }
                }
            }
            .navigationTitle(display.destination)
        } else {
            ContentUnavailableView("Choose a destination", systemImage: "mappin")
        }
    }

    static func color(_ tone: ReachDisplay.Tone) -> Color {
        switch tone {
        case .success: .conceptSuccess
        case .warning: .conceptWarning
        case .neutral: .secondary
        }
    }
}
