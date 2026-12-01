import FeatureCore
import SwiftUI
import TaycanCompanionDesignSystem
import TaycanCompanionDomain

public struct VehicleScreen: View {
    @Environment(VehicleModel.self) private var model

    public init() {}

    public var body: some View {
        @Bindable var model = model
        ScreenTimeline { date in
            VehicleContent(date: date)
        }
        .navigationTitle(model.selectedVehicle?.displayName ?? String(appLocalized: "Vehicle"))
        .navigationBarTitleDisplayMode(.inline)
        .toolbarTitleMenu { VehicleTitleMenu() }
        .toolbar { VehicleToolbar() }
        .refreshable { await model.refresh() }
        .task(id: model.selectedID) { await model.load() }
    }
}

private struct VehicleContent: View {
    @Environment(VehicleModel.self) private var model
    let date: Date

    var body: some View {
        switch model.phase {
        case .failed(let error) where model.reading == nil:
            VehicleErrorView(error: error)
        default:
            if let display = model.display(at: date) {
                AdaptiveList {
                    VehicleStageSection(display: display)
                    VehicleHero(display: display, date: date)
                    VehicleReachSection()
                    VehicleChargingSection()
                    VehicleDetailsSection(rows: display.details)
                    VehicleTiresSection(rows: display.tires)
                }
            } else {
                AdaptiveList {
                    VehicleHero(display: VehicleModel.placeholder, date: date)
                    VehicleDetailsSection(rows: VehicleModel.placeholder.details)
                }
                .redacted(reason: .placeholder)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(Text("Loading the car's status"))
            }
        }
    }
}

private struct VehicleTitleMenu: View {
    @Environment(VehicleModel.self) private var model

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

private struct VehicleToolbar: ToolbarContent {
    @Environment(VehicleModel.self) private var model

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

private struct VehicleReachSection: View {
    @Environment(\.openURL) private var openURL

    var body: some View {
        if let link = URL(string: "taycancompanion://map/reach") {
            Section {
                Button {
                    openURL(link)
                } label: {
                    HStack {
                        Label {
                            Text("Can I make it?")
                        } icon: {
                            Image(systemName: "map")
                                .foregroundStyle(Color.conceptContrastMedium)
                                .accessibilityHidden(true)
                        }
                        Spacer(minLength: .spaceS)
                        Image(systemName: "chevron.forward")
                            .font(.footnote.weight(.semibold))
                            .foregroundStyle(.tertiary)
                            .accessibilityHidden(true)
                    }
                }
                .tint(.primary)
            }
        }
    }
}

private struct VehicleChargingSection: View {
    @Environment(VehicleModel.self) private var model
    @Environment(\.openURL) private var openURL

    var body: some View {
        if let line = model.chargingLine(), let link = URL(string: "taycancompanion://charging") {
            Section {
                Button {
                    openURL(link)
                } label: {
                    Label {
                        Text(line)
                    } icon: {
                        Image(systemName: "bolt")
                            .foregroundStyle(Color.conceptSuccess)
                            .accessibilityHidden(true)
                    }
                }
                .tint(.primary)
            }
        }
    }
}

private struct VehicleStageSection: View {
    @Environment(VehicleModel.self) private var model
    @Environment(\.flatControls) private var flatControls
    let display: VehicleDisplay

    var body: some View {
        if !flatControls, let vehicle = model.selectedVehicle, vehicle.modelLine == "Taycan" {
            Section {
                VehicleStage(
                    vehicleName: vehicle.displayName, paint: model.paint.color,
                    light: model.chargeLight.barState, fraction: display.fraction)
            }
            .containerValue(\.isHeroSection, true)
        }
    }
}
