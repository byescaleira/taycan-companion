import SwiftUI
import TaycanCompanionDesignSystem

struct VehicleChips: View {
    let chips: [VehicleDisplay.ChipItem]

    var body: some View {
        if !chips.isEmpty {
            FlowLayout(spacing: .spaceS) {
                ForEach(chips) { chip in
                    Chip(chip.title, color: chip.tone.color, shape: .capsule, symbol: chip.symbol)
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
