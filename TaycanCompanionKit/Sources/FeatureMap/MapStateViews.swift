import SwiftUI
import TaycanCompanionDesignSystem

struct MapBanner: View {
    @Environment(MapModel.self) private var model

    var body: some View {
        if let banner = model.banner {
            AdaptiveRow(spacing: .spaceS) {
                Label(
                    banner, systemImage: model.isOffline ? "wifi.slash" : "exclamationmark.triangle"
                )
                .frame(maxWidth: .infinity, alignment: .leading)
                if model.showsTryAgain {
                    Button("Try Again") { Task { await model.refresh() } }
                        .buttonStyle(.borderless)
                        .disabled(model.isRefreshing)
                }
            }
            .font(.footnote.weight(.medium))
            .padding(.spaceM)
            .background(.regularMaterial, in: .rect(cornerRadius: .radiusM))
            .padding(.horizontal, .spaceL)
            .padding(.top, .spaceS)
            .accessibilityElement(children: .combine)
        }
    }
}

struct MapFailureView: View {
    @Environment(MapModel.self) private var model

    var body: some View {
        ContentUnavailableView {
            Label("Couldn't load chargers", systemImage: "bolt.slash")
        } description: {
            Text(
                "Check the connection and try again. In Settings › Demo you can switch the simulated network back to Normal."
            )
        } actions: {
            Button("Try Again") { Task { await model.refresh() } }
                .primaryButton()
                .disabled(model.isRefreshing)
        }
    }
}
