import FeatureCore
import SwiftUI
import TaycanCompanionDesignSystem

struct VehicleHero: View {
    @Environment(VehicleModel.self) private var model
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let display: VehicleDisplay
    let date: Date

    var body: some View {
        Section {
            MaterialTiltReader {
                HeroCard(material: .brushedAluminum, tint: model.paint.color) {
                    VStack(spacing: .spaceM) {
                        VStack(spacing: .spaceM) {
                            VStack(spacing: .space2XS) {
                                if let name = model.selectedVehicle?.displayName {
                                    Text(name)
                                        .font(.rowTitle)
                                        .foregroundStyle(.companion)
                                }
                                Text(display.percent)
                                    .font(.amountHero)
                                    .contentTransition(
                                        reduceMotion
                                            ? .identity : .numericText(value: display.fraction))
                                Text("Estimated range \(display.range)")
                                    .font(.title3)
                                    .foregroundStyle(.companion)
                            }
                            LightBar(
                                fraction: display.fraction, limit: nil,
                                state: model.chargeLight.barState, color: model.paint.color)
                            VehicleChips(chips: display.chips)
                        }
                        .accessibilityElement(children: .ignore)
                        .accessibilityLabel(display.accessibilityLabel)
                        VehicleFreshness(date: date)
                    }
                    .multilineTextAlignment(.center)
                }
            }
        } footer: {
            Text(model.heroFooter)
        }
        .containerValue(\.isHeroSection, true)
    }
}

private struct VehicleFreshness: View {
    @Environment(VehicleModel.self) private var model
    let date: Date

    var body: some View {
        AdaptiveRow(spacing: .spaceS) {
            if let text = model.freshnessText(at: date) {
                Text(text).font(.footnote).foregroundStyle(.companion).accessibilityHidden(true)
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
