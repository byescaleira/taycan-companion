import SwiftUI
import TaycanCompanionDesignSystem

public struct MaterialTiltReader<Content: View>: View {
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.flatControls) private var flatControls
    @State private var tilt = DeviceTilt()
    private let content: Content

    public init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    public var body: some View {
        content
            .environment(\.materialTilt, tilt.angle)
            .onAppear { tilt.update(isAllowed: isAllowed) }
            .onDisappear { tilt.stop() }
            .onChange(of: isAllowed) { _, allowed in tilt.update(isAllowed: allowed) }
    }

    private var isAllowed: Bool {
        scenePhase == .active && !reduceMotion && !flatControls && !MotionBudget.isConstrained
    }
}
