import FeatureCore
import SwiftUI
import TaycanCompanionDesignSystem
import TaycanCompanionDomain

public struct TripsScreen: View {
    @Environment(TripsModel.self) private var model

    public init() {}

    public var body: some View {
        @Bindable var model = model
        TripsContent()
            .navigationTitle(model.selectedVehicle?.displayName ?? String(appLocalized: "Trips"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbarTitleMenu { TripsTitleMenu() }
            .toolbar { TripsToolbar() }
            .refreshable { await model.refresh() }
            .task(id: model.selectedID) { await model.load() }
    }
}

private struct TripsContent: View {
    @Environment(TripsModel.self) private var model

    var body: some View {
        switch model.phase {
        case .failed(let error) where model.reading == nil:
            TripsErrorView(error: error)
        default:
            if let display = model.display() {
                if display.rows.isEmpty {
                    TripsEmptyView()
                } else {
                    AdaptiveList {
                        TripsSummarySection(display: display)
                        TripsListSection(rows: display.rows)
                    }
                }
            } else {
                AdaptiveList {
                    TripsSummarySection(display: TripsModel.placeholder)
                    TripsListSection(rows: TripsModel.placeholder.rows)
                }
                .redacted(reason: .placeholder)
                .disabled(true)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(Text("Loading trips"))
            }
        }
    }
}

private struct TripsTitleMenu: View {
    @Environment(TripsModel.self) private var model

    var body: some View {
        ForEach(model.vehicles) { vehicle in
            Button {
                model.select(vehicle.id)
            } label: {
                if vehicle.id == model.selectedID {
                    Label(vehicle.displayName, systemImage: "checkmark")
                } else {
                    Text(vehicle.displayName)
                }
            }
        }
    }
}

private struct TripsToolbar: ToolbarContent {
    @Environment(TripsModel.self) private var model

    var body: some ToolbarContent {
        ToolbarItem(placement: .primaryAction) {
            Button("Refresh", systemImage: "arrow.clockwise") {
                Task { await model.refresh() }
            }
            .disabled(model.isRefreshing || model.selectedID == nil)
            .tint(Color.conceptPrimary)
        }
    }
}

extension TripsModel {
    public static let placeholder = TripsDisplay(
        average: "00.0 kWh/100 km", totals: "000 km · 0 trips", averageValue: nil,
        unit: "kWh/100 km",
        rows: (1...3).map {
            TripsDisplay.Row(
                id: TripID("placeholder-\($0)"), title: "Home → Office", date: "Today, 0:00 AM",
                detail: "00.0 km · 00.0 kWh/100 km", consumption: nil, accessibilityLabel: "")
        }, accessibilityLabel: "")
}
