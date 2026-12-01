import SwiftUI

extension View {
    public func iconShadow() -> some View {
        shadow(color: .black.opacity(.opacityFill), radius: .spaceM, y: .spaceS)
    }
}
