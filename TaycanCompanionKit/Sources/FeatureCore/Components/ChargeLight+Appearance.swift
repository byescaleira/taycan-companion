import SwiftUI
import TaycanCompanionDesignSystem
import TaycanCompanionDomain

extension ChargeLight {
    public var barState: LightBarState {
        switch self {
        case .off: .off
        case .on: .on
        case .charging: .pulsing
        case .stale: .dimmed
        }
    }
}

extension PaintColor {
    public var color: Color {
        isNeutral ? Color.conceptPrimary : Color(paint: light, dark: dark)
    }
}
