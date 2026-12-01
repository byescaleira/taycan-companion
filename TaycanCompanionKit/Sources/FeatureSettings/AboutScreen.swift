import FeatureCore
import SwiftUI
import TaycanCompanionDesignSystem
import TaycanCompanionResource

struct AboutScreen: View {
    var body: some View {
        ModelHost(AboutModel()) { AboutPage() }
    }
}

private struct AboutPage: View {
    var body: some View {
        SettingsPage("About Taycan Companion Concept") {
            AboutHeroSection()
            AboutValuesSection()
            #if !os(tvOS)
                AboutShareSection()
            #endif
            AboutLinksSection()
            AboutCreditsSection()
        }
    }
}

private struct AboutHeroSection: View {
    @Environment(SettingsModel.self) private var settings
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var isShown = false

    var body: some View {
        Section {
            VStack(spacing: .spaceM) {
                Group {
                    if let crest = TaycanCompanionResourceImage.brand(
                        TaycanCompanionResourceImage.crest)
                    {
                        crest
                            .resizable()
                            .scaledToFit()
                            .frame(height: .badgeXL * 1.5)
                            .clipShape(.rect(cornerRadius: .radiusM, style: .continuous))
                            .accessibilityHidden(true)
                    } else {
                        AppIconImage(icon: settings.appIcon, size: .badgeXL * 1.5)
                    }
                }
                .iconShadow()
                .scaleEffect(isShown || reduceMotion ? 1 : 0.7)
                .opacity(isShown || reduceMotion ? 1 : 0)
                VStack(spacing: .space2XS) {
                    Text(verbatim: "Taycan Companion Concept").font(.titleLarge)
                    if let wordmark = TaycanCompanionResourceImage.brand(
                        TaycanCompanionResourceImage.wordmark)
                    {
                        wordmark
                            .resizable()
                            .scaledToFit()
                            .frame(height: .spaceL)
                            .foregroundStyle(.primary)
                            .accessibilityHidden(true)
                    }
                    Text("Version \(settings.info.version)")
                        .font(.subheadline)
                        .foregroundStyle(.companion)
                        .monospacedDigit()
                }
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, .spaceM)
            .animation(reduceMotion ? nil : .bouncy, value: isShown)
            .accessibilityElement(children: .combine)
            .task { isShown = true }
        }
    }
}
