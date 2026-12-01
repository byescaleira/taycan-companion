import FeatureCore
import SwiftUI
import TaycanCompanionDesignSystem
import TaycanCompanionDomain

public struct ChargingScreen: View {
    @Environment(ChargingModel.self) private var model
    @Environment(\.scenePhase) private var scenePhase

    public init() {}

    public var body: some View {
        @Bindable var model = model
        ScreenTimeline { _ in
            ChargingContent()
        }
        .navigationTitle(model.selectedVehicle?.displayName ?? String(appLocalized: "Charging"))
        .navigationBarTitleDisplayMode(.inline)
        .toolbarTitleMenu { ChargingTitleMenu() }
        .toolbar { ChargingToolbar() }
        .refreshable { await model.refresh() }
        .task(id: PollKey(id: model.selectedID, isActive: scenePhase == .active)) {
            await model.load()
            guard scenePhase == .active else { return }
            await model.poll()
        }
        .sheet(isPresented: $model.isEditingSchedule) {
            ChargingScheduleSheet()
        }
    }
}

private struct PollKey: Equatable {
    let id: VehicleID?
    let isActive: Bool
}

private struct ChargingContent: View {
    @Environment(ChargingModel.self) private var model

    var body: some View {
        switch model.phase {
        case .failed(let error) where model.reading == nil:
            ChargingErrorView(error: error)
        default:
            if model.isUnplugged {
                ChargingUnpluggedView()
            } else if let display = model.display() {
                AdaptiveList {
                    ChargingHero(display: display)
                    ChargingDetailsSection(rows: display.rows)
                    ChargingScheduleRow()
                }
            } else {
                AdaptiveList {
                    ChargingHero(display: ChargingModel.placeholder)
                    ChargingDetailsSection(rows: ChargingModel.placeholder.rows)
                }
                .redacted(reason: .placeholder)
                .disabled(true)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(Text("Loading the charging status"))
            }
        }
    }
}

private struct ChargingTitleMenu: View {
    @Environment(ChargingModel.self) private var model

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

private struct ChargingToolbar: ToolbarContent {
    @Environment(ChargingModel.self) private var model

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

extension ChargingModel {
    public static let placeholder = ChargingDisplay(
        name: "Taycan 4S", percent: "00%", fraction: 0, limit: "Limit 00%", status: "Plugged in",
        headline: "Charges to 00% in 00 min", result: nil,
        rows: [
            ChargingDisplay.Row(
                id: "charger", title: String(appLocalized: "Charger"), value: "Home (00 kW)",
                symbol: "powerplug", isAvailable: true)
        ], action: .start(isEnabled: false), accessibilityLabel: "")
}
