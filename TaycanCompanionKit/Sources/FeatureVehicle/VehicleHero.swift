import SwiftUI
import TaycanCompanionDesignSystem

struct VehicleHero: View {
    @Environment(VehicleModel.self) private var model
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.appTint) private var appTint
    @State private var shownFraction = 0.0
    let display: VehicleDisplay
    let date: Date

    var body: some View {
        Section {
            VStack(spacing: .spaceM) {
                VStack(spacing: .spaceM) {
                    VStack(spacing: .space2XS) {
                        Text(display.percent)
                            .font(.amountHero)
                            .contentTransition(
                                reduceMotion ? .identity : .numericText(value: display.fraction))
                        Text("Estimated range \(display.range)")
                            .font(.title3)
                            .foregroundStyle(.secondary)
                    }
                    ProgressBar(value: shownFraction, color: appTint)
                    VehicleChips(chips: display.chips)
                }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(display.accessibilityLabel)
                VehicleFreshness(date: date)
            }
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity)
            .padding(.vertical, .spaceL)
        } footer: {
            if let footer = model.refreshFooter {
                Text(footer)
            }
        }
        .onAppear { fill(display.fraction) }
        .onChange(of: display.fraction) { _, value in fill(value) }
    }

    private func fill(_ value: Double) {
        if reduceMotion {
            shownFraction = value
        } else {
            withAnimation(.smooth(duration: 1)) { shownFraction = value }
        }
    }
}

private struct VehicleFreshness: View {
    @Environment(VehicleModel.self) private var model
    let date: Date

    var body: some View {
        AdaptiveRow(spacing: .spaceS) {
            if let text = model.freshnessText(at: date) {
                Text(text).font(.footnote).foregroundStyle(.secondary).accessibilityHidden(true)
            }
            if model.showsRefreshInHero(at: date) {
                Button("Refresh") { Task { await model.refresh() } }
                    .font(.footnote.weight(.semibold))
                    .buttonStyle(.borderless)
                    .disabled(model.isRefreshing)
            }
        }
    }
}
