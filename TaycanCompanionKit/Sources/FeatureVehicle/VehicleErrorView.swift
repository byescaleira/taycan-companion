import SwiftUI
import TaycanCompanionDesignSystem
import TaycanCompanionDomain

struct VehicleErrorView: View {
    @Environment(VehicleModel.self) private var model
    let error: TaycanCompanionError

    var body: some View {
        ContentUnavailableView {
            Label(
                error.errorDescription ?? String(appLocalized: "Couldn't reach your car"),
                systemImage: "car.side")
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
