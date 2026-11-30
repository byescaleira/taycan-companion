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

    var body: some View {
        ContentUnavailableView {
            Label("Plug in to charge", systemImage: "powerplug")
        } description: {
            Text(model.unpluggedText)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(.groupedBackground)
    }
}
