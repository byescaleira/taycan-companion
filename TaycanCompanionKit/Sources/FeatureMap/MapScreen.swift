import FeatureCore
import SwiftUI
import TaycanCompanionDesignSystem
import TaycanCompanionDomain

public struct MapScreen: View {
    @Environment(MapModel.self) private var model
    @Environment(TaycanCompanionNavigation.self) private var navigation
    @Environment(\.horizontalSizeClass) private var sizeClass
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    public init() {}

    public var body: some View {
        @Bindable var model = model
        let isWide = sizeClass == .regular && !dynamicTypeSize.isAccessibilitySize
        MapContent(isWide: isWide)
            .navigationTitle(model.selectedVehicle?.displayName ?? String(appLocalized: "Map"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbarTitleMenu { MapTitleMenu() }
            .navigationSubtitle(model.filterSubtitle)
            .toolbar { MapToolbar(isWide: isWide) }
            .safeAreaInset(edge: .bottom) { ReachButton() }
            .task(id: model.selectedID) { await model.load() }
            .onChange(of: navigation.opensReach, initial: true) { _, opens in
                if opens, navigation.consumeReach() { model.openReach() }
            }
            .sheet(item: $model.selectedChargerID) { id in
                ChargerSheet(id: id)
            }
            .sheet(isPresented: $model.isChoosingDestination, onDismiss: model.clearDestination) {
                ReachSheet()
            }
    }
}

private struct MapContent: View {
    @Environment(MapModel.self) private var model
    let isWide: Bool

    var body: some View {
        Group {
            if isWide {
                HStack(spacing: .zero) {
                    ChargerListView()
                        .frame(maxWidth: .infinity)
                    ChargerMapView()
                        .frame(maxWidth: .infinity)
                }
            } else if model.layout == .list {
                ChargerListView()
            } else {
                ChargerMapView()
            }
        }
        .safeAreaInset(edge: .top) { MapBanner() }
    }
}

private struct ReachButton: View {
    @Environment(MapModel.self) private var model

    var body: some View {
        VStack(spacing: .spaceXS) {
            Button("Can I make it?", systemImage: "map") { model.openReach() }
                .primaryButton()
                .disabled(model.map == nil)
                .accessibilityHint(
                    model.map == nil ? Text("Needs the chargers. Pull to refresh.") : Text(""))
            if model.map == nil {
                Text("Needs the chargers. Pull to refresh.")
                    .font(.footnote)
                    .foregroundStyle(.companion)
                    .accessibilityHidden(true)
            }
        }
        .padding(.horizontal, .spaceL)
        .padding(.bottom, .spaceS)
    }
}

private struct MapTitleMenu: View {
    @Environment(MapModel.self) private var model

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

private struct MapToolbar: ToolbarContent {
    @Environment(MapModel.self) private var model
    let isWide: Bool

    var body: some ToolbarContent {
        @Bindable var model = model
        if !isWide {
            ToolbarItem(placement: .topBarLeading) {
                if model.layout == .map {
                    Button("List", systemImage: "list.bullet") { model.layout = .list }
                        .tint(Color.conceptPrimary)
                } else {
                    Button("Map", systemImage: "map") { model.layout = .map }
                        .tint(Color.conceptPrimary)
                }
            }
        }
        ToolbarItem(placement: .primaryAction) {
            if model.phase == .loading, model.map == nil {
                ProgressView()
            } else {
                Menu("Filter", systemImage: "line.3.horizontal.decrease") {
                    Picker("Filter", selection: $model.filter) {
                        ForEach(MapModel.Filter.allCases, id: \.self) {
                            Text(MapModel.filterTitle($0)).tag($0)
                        }
                    }
                }
                .badge(model.filter == .fastDC ? 1 : 0)
                .accessibilityValue(MapModel.filterTitle(model.filter))
                .tint(Color.conceptPrimary)
            }
        }
    }
}
