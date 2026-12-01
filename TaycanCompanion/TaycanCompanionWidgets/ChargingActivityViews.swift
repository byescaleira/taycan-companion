import AppIntents
import SwiftUI
import TaycanCompanionDesignSystem
import TaycanCompanionDomain
import WidgetKit

struct ChargingLockScreenView: View {
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    let attributes: ChargingActivityAttributes
    let state: ChargingActivitySnapshot
    let isStale: Bool

    private var stacked: AnyLayout {
        dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: .spaceS))
            : AnyLayout(HStackLayout(alignment: .firstTextBaseline))
    }

    var body: some View {
        VStack(alignment: .leading, spacing: .spaceS) {
            stacked {
                VStack(alignment: .leading, spacing: .space2XS) {
                    Text(attributes.displayName)
                        .font(.rowTitle)
                    ChargingPercentText(state: state)
                        .font(.amountTitle)
                }
                Spacer(minLength: .zero)
                VStack(alignment: .leading, spacing: .space2XS) {
                    ChargingRemainingText(state: state)
                        .font(.rowTitle)
                    ChargingPowerText(state: state)
                        .font(.rowDetail)
                        .foregroundStyle(.secondary)
                }
            }
            .accessibilityElement(children: .combine)
            ChargingTimeBar(state: state)
            stacked {
                ChargingFooterText(state: state, isStale: isStale)
                    .font(.rowDetail)
                    .foregroundStyle(.secondary)
                Spacer(minLength: .zero)
                ChargingStopButton(attributes: attributes, state: state)
            }
        }
        .padding(.spaceL)
        .opacity(isStale ? .opacityStrong : 1)
    }
}

struct ChargingIslandBottom: View {
    let attributes: ChargingActivityAttributes
    let state: ChargingActivitySnapshot
    let isStale: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: .spaceS) {
            ChargingTimeBar(state: state)
            HStack {
                ChargingFooterText(state: state, isStale: isStale)
                    .font(.rowDetail)
                    .foregroundStyle(.secondary)
                Spacer()
                ChargingStopButton(attributes: attributes, state: state)
            }
        }
        .opacity(isStale ? .opacityStrong : 1)
    }
}

struct ChargingPercentText: View {
    let state: ChargingActivitySnapshot

    var body: some View {
        Text(Double(state.percent) / 100, format: .percent)
            .fontWeight(.semibold)
            .monospacedDigit()
    }
}

struct ChargingRemainingText: View {
    let state: ChargingActivitySnapshot

    var body: some View {
        if state.phase == .charging, state.endDate > .now {
            Text(timerInterval: Date.now...state.endDate, countsDown: true)
                .monospacedDigit()
                .multilineTextAlignment(.trailing)
        } else if state.phase == .completed {
            Text("Charged to \(state.percent)%")
        } else {
            Text("Charging stopped")
        }
    }
}

struct ChargingPowerText: View {
    let state: ChargingActivitySnapshot

    var body: some View {
        if let power = state.powerKW, state.phase == .charging {
            Text(
                Measurement(value: power, unit: UnitPower.kilowatts),
                format: .measurement(
                    width: .abbreviated, numberFormatStyle: .number.precision(.fractionLength(0))))
        } else {
            Text(verbatim: "—")
        }
    }
}

struct ChargingFooterText: View {
    let state: ChargingActivitySnapshot
    let isStale: Bool

    var body: some View {
        if isStale {
            Text("No update since \(state.updateDate, format: .dateTime.hour().minute())")
        } else if state.phase == .charging {
            Text("Full at \(state.endDate.roundedUpToMinute(), format: .dateTime.hour().minute())")
        } else {
            Text("Limit \(state.limitPercent)%")
        }
    }
}

struct ChargingTimeBar: View {
    let state: ChargingActivitySnapshot

    var body: some View {
        if state.phase == .charging {
            ProgressBar(start: state.startDate, end: state.endDate, color: .conceptSuccess)
                .accessibilityHidden(true)
        } else {
            ProgressBar(value: Double(state.percent) / 100, color: .conceptSuccess)
                .accessibilityHidden(true)
        }
    }
}

struct ChargingStopButton: View {
    let attributes: ChargingActivityAttributes
    let state: ChargingActivitySnapshot

    var body: some View {
        if state.phase == .charging {
            Button(intent: StopChargingIntent(vehicleID: attributes.vehicleID)) {
                Label("Stop", systemImage: "stop.fill")
                    .font(.buttonLabel)
            }
            .accessibilityLabel(Text("Stop charging"))
            .tint(.conceptPrimary)
        }
    }
}
