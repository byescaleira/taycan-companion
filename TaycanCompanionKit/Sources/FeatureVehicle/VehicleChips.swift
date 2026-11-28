import SwiftUI
import TaycanCompanionDesignSystem

struct VehicleChips: View {
    let chips: [VehicleDisplay.ChipItem]

    var body: some View {
        if !chips.isEmpty {
            FlowLayout(spacing: .spaceS) {
                ForEach(chips) { chip in
                    HStack(spacing: .space2XS) {
                        Image(systemName: chip.symbol).accessibilityHidden(true)
                        Text(chip.title)
                    }
                    .font(.chipLabel)
                    .foregroundStyle(chip.tone.color)
                    .padding(.horizontal, .spaceM)
                    .padding(.vertical, .spaceXS)
                    .background(chip.tone.color.opacity(.opacityTint), in: .capsule)
                    .fixedSize()
                }
            }
            .frame(maxWidth: .infinity)
        }
    }
}

extension VehicleDisplay.ChipItem.Tone {
    var color: Color {
        switch self {
        case .neutral: .conceptContrastHigh
        case .info: .info
        case .success: .positive
        case .warning: .warning
        }
    }
}
