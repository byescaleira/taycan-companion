import FeatureCore
import SwiftUI
import TaycanCompanionDesignSystem

struct ChargingHero: View {
    @Environment(ChargingModel.self) private var model
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let display: ChargingDisplay

    var body: some View {
        Section {
            MaterialTiltReader {
                HeroCard(material: .titanium, tint: model.paint.color) {
                    VStack(spacing: .spaceM) {
                        VStack(spacing: .spaceM) {
                            VStack(spacing: .space2XS) {
                                Text(display.name)
                                    .font(.rowTitle)
                                    .foregroundStyle(.companion)
                                Text(display.percent)
                                    .font(.amountHero)
                                    .contentTransition(
                                        reduceMotion
                                            ? .identity : .numericText(value: display.fraction))
                                Text(display.limit)
                                    .font(.title3)
                                    .foregroundStyle(.companion)
                            }
                            LightBar(
                                fraction: display.fraction, limit: model.limitFraction,
                                state: model.chargeLight.barState, color: model.paint.color)
                            VStack(spacing: .space2XS) {
                                Text(display.status)
                                    .font(.footnote)
                                    .foregroundStyle(.companion)
                                Text(display.headline)
                                    .font(.rowTitle)
                                if let result = display.result {
                                    Text(result)
                                        .font(.footnote)
                                        .foregroundStyle(.companion)
                                }
                            }
                        }
                        .accessibilityElement(children: .ignore)
                        .accessibilityLabel(display.accessibilityLabel)
                        ChargingActionButton(action: display.action)
                    }
                    .multilineTextAlignment(.center)
                }
            }
        } footer: {
            if model.footer != nil || model.activitiesNotice != nil {
                VStack(alignment: .leading, spacing: .spaceS) {
                    if let footer = model.footer {
                        Text(footer)
                    }
                    if let notice = model.activitiesNotice {
                        Label(notice, systemImage: "rectangle.badge.xmark")
                    }
                }
            }
        }
        .containerValue(\.isHeroSection, true)
    }
}

private struct ChargingActionButton: View {
    @Environment(ChargingModel.self) private var model
    let action: ChargingDisplay.Action

    var body: some View {
        switch action {
        case .start(let isEnabled):
            Button {
                Task { await model.start() }
            } label: {
                label(String(appLocalized: "Start charging"))
            }
            .primaryButton()
            .disabled(!isEnabled)
        case .stop(let isEnabled):
            Button {
                Task { await model.stop() }
            } label: {
                label(String(appLocalized: "Stop charging"))
            }
            .primaryButton()
            .disabled(!isEnabled)
        }
    }

    @ViewBuilder private func label(_ title: String) -> some View {
        if model.isSending {
            ProgressView()
                .accessibilityLabel(Text(title))
        } else {
            Text(title)
        }
    }
}
