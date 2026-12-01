import FeatureCore
import SwiftUI
import TaycanCompanionDesignSystem
import TaycanCompanionDomain

struct ChargingErrorView: View {
    @Environment(ChargingModel.self) private var model
    let error: TaycanCompanionError

    var body: some View {
        ContentUnavailableView {
            Label(
                error.errorDescription ?? String(appLocalized: "Couldn't reach your car"),
                systemImage: "bolt.car")
        } description: {
            Text(
                "Check the connection and try again. In Settings › Demo you can switch the simulated network back to Normal."
            )
        } actions: {
            Button("Try Again") { Task { await model.refresh() } }
                .primaryButton()
                .disabled(model.isRefreshing)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(.groupedBackground)
    }
}

struct ChargingUnpluggedView: View {
    @Environment(ChargingModel.self) private var model
    @Environment(\.openURL) private var openURL

    var body: some View {
        ContentUnavailableView {
            Label("Plug in to charge", systemImage: "powerplug")
        } description: {
            Text(model.unpluggedText)
        } actions: {
            if let link = URL(string: "taycancompanion://map") {
                Button("Find a charger", systemImage: "map") { openURL(link) }
                    .primaryButton()
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(.groupedBackground)
    }
}
