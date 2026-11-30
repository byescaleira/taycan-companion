import FeatureCore
import SwiftUI
import TaycanCompanionDesignSystem
import TaycanCompanionDomain

struct TripsErrorView: View {
    @Environment(TripsModel.self) private var model
    let error: TaycanCompanionError

    var body: some View {
        ContentUnavailableView {
            Label(
                error.errorDescription ?? String(appLocalized: "Couldn't reach your car"),
                systemImage: "road.lanes")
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

struct TripsEmptyView: View {
    var body: some View {
        ContentUnavailableView {
            Label("No trips in the last 30 days", systemImage: "road.lanes")
        } description: {
            Text("Trips appear here after each drive, with distance and consumption.")
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(.groupedBackground)
    }
}
