import SwiftUI

public enum LightBarState: Sendable {
    case off, on, pulsing, dimmed
}

public struct LightBar: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.flatControls) private var flatControls
    @Environment(\.materialTime) private var fixedTime
    private let model: LightBarModel
    private let state: LightBarState
    private let color: Color

    public init(fraction: Double, limit: Double?, state: LightBarState, color: Color) {
        model = .make(fraction: fraction, limit: limit)
        self.state = state
        self.color = color
    }

    public var body: some View {
        Group {
            if state == .pulsing, !reduceMotion, !flatControls, fixedTime == nil,
                !MotionBudget.isConstrained
            {
                TimelineView(.animation) { context in
                    segments(time: context.date.timeIntervalSinceReferenceDate)
                }
            } else {
                segments(time: nil)
            }
        }
        .frame(height: .barHeight + .ledMarker * 2)
        .accessibilityHidden(true)
    }

    private func segments(time: TimeInterval?) -> some View {
        HStack(spacing: .ledSpacing) {
            ForEach(0..<model.count, id: \.self) { index in
                segment(index, time: time)
            }
        }
    }

    private func segment(_ index: Int, time: TimeInterval?) -> some View {
        let isLit = index < model.lit
        let pulse = time.map { LightBarModel.pulse(at: $0, segment: index, lit: model.lit) } ?? 0
        return Capsule()
            .fill(fill(isLit: isLit, pulse: pulse))
            .overlay {
                if state == .off, isLit {
                    Capsule().strokeBorder(color.opacity(.opacitySoft), lineWidth: 1)
                }
            }
            .shadow(
                color: isLit && state != .off && !flatControls
                    ? color.opacity(.opacitySoft + .opacitySoft * pulse) : .clear,
                radius: .space2XS
            )
            .frame(height: .barHeight)
            .overlay(alignment: .trailing) {
                if index == model.limitIndex {
                    Capsule()
                        .fill(Color.conceptPrimary)
                        .frame(width: .ledMarker, height: .barHeight + .ledMarker * 2)
                        .offset(x: (.ledSpacing + .ledMarker) / 2)
                }
            }
    }

    private func fill(isLit: Bool, pulse: Double) -> Color {
        guard isLit else { return Color.conceptContrastLow }
        switch state {
        case .off: return Color.conceptContrastLow.opacity(.opacitySoft)
        case .on: return color
        case .pulsing: return color.mix(with: .white, by: pulse * 0.45)
        case .dimmed: return color.opacity(.opacitySoft)
        }
    }
}
