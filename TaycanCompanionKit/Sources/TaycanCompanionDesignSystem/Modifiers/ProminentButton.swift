import SwiftUI

extension EnvironmentValues {
    @Entry public var flatControls = false
}

extension View {
    public func prominentButton() -> some View {
        modifier(ProminentButtonStyle())
    }

    public func primaryButton() -> some View {
        modifier(PrimaryButtonLabel())
            .prominentButton()
            .controlSize(.large)
            .buttonSizing(.flexible)
            .font(.concept(.headline, weight: .semibold))
    }
}

private struct PrimaryButtonLabel: ViewModifier {
    @Environment(\.colorScheme) private var colorScheme

    func body(content: Content) -> some View {
        content.foregroundStyle(colorScheme == .dark ? Color.black : Color.white)
    }
}

private struct ProminentButtonStyle: ViewModifier {
    @Environment(\.flatControls) private var flatControls

    @ViewBuilder func body(content: Content) -> some View {
        #if os(visionOS)
            content.buttonStyle(.borderedProminent)
        #else
            if flatControls {
                content.buttonStyle(FlatProminentStyle())
            } else {
                content.buttonStyle(.glassProminent)
            }
        #endif
    }
}

private struct FlatProminentStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .padding(.vertical, .spaceM)
            .padding(.horizontal, .spaceL)
            .frame(maxWidth: .infinity)
            .background(Color.conceptPrimary.opacity(isEnabled ? 1 : .opacitySoft), in: .capsule)
    }
}
