import FeatureCore
import StoreKit
import SwiftUI
import TaycanCompanionDesignSystem
import TaycanCompanionResource

struct AboutValuesSection: View {
    var body: some View {
        Section {
            IconRow(
                "Unofficial concept",
                detail: "Unofficial concept made for a job interview, not affiliated with Porsche.",
                symbol: "info.circle", color: .conceptPrimary)
            IconRow(
                "Sample data",
                detail: "Vehicle data is sample data served by a simulated API inside the app.",
                symbol: "server.rack", color: .conceptInfo)
            IconRow(
                "Nothing leaves this device", detail: "No account, no tracking, no network calls.",
                symbol: "hand.raised", color: .conceptSuccess)
        } header: {
            Text("About This Concept").sectionTitle()
        }
    }
}

#if !os(tvOS)
    struct AboutShareSection: View {
        var body: some View {
            Section {
                VStack(spacing: .spaceM) {
                    VStack(spacing: .spaceXS) {
                        Text("Know someone who'd like this concept?").font(.titleMedium)
                        Text("It was built in the open, with an AI spec-driven process.")
                            .foregroundStyle(.companion)
                    }
                    TaycanCompanionAnimationView(.launch)
                        .frame(maxWidth: 200)
                        .accessibilityHidden(true)
                    AboutShareButton()
                }
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity)
                .padding(.vertical, .spaceS)
            }
        }
    }

    private struct AboutShareButton: View {
        @Environment(SettingsModel.self) private var settings
        @Environment(AboutModel.self) private var about

        var body: some View {
            if let url = settings.info.appStoreURL {
                ShareLink(
                    item: url, message: Text(about.shareMessage),
                    preview: SharePreview(
                        "Taycan Companion Concept",
                        image: TaycanCompanionResourceImage.appIcon(settings.appIcon.previewName))
                ) {
                    label
                }
                .primaryButton()
            } else {
                ShareLink(item: about.shareMessage) { label }
                    .primaryButton()
            }
        }

        private var label: some View {
            Label("Share the concept", systemImage: "square.and.arrow.up")
        }
    }
#endif

struct AboutLinksSection: View {
    @Environment(SettingsModel.self) private var settings
    @Environment(\.appTint) private var appTint

    var body: some View {
        Section {
            AboutRateRow()
            DisclosureLink {
                WhatsNewScreen()
            } label: {
                IconRow("What's New", symbol: "sparkles", color: .companion)
            }
            ForEach(Array(settings.info.links.enumerated()), id: \.element.id) { index, link in
                Link(destination: link.url) {
                    AboutLinkLabel(
                        title: link.title, symbol: link.symbol,
                        color: index.isMultiple(of: 2) ? appTint : .companion)
                }
            }
        } header: {
            Text("Help and Feedback").sectionTitle()
        }
    }
}

private struct AboutRateRow: View {
    @Environment(SettingsModel.self) private var settings
    @Environment(\.appTint) private var appTint
    @Environment(\.openURL) private var openURL
    #if !os(tvOS)
        @Environment(\.requestReview) private var requestReview
    #endif

    var body: some View {
        #if os(tvOS)
            if let url = settings.info.reviewURL {
                Button {
                    openURL(url)
                } label: {
                    label
                }
            }
        #else
            Button {
                if let url = settings.info.reviewURL { openURL(url) } else { requestReview() }
            } label: {
                label
            }
        #endif
    }

    private var label: some View {
        AboutLinkLabel(title: "Rate the Concept", symbol: "star", color: appTint)
    }
}

struct AboutCreditsSection: View {
    @Environment(AboutModel.self) private var about

    var body: some View {
        Section {
            IconRow(
                "Made by Rafael Escaleira",
                detail: "An iOS engineer's take on an EV companion app.", symbol: "person",
                color: .conceptWarning)
            if let url = about.lottieURL {
                Link(destination: url) {
                    AboutLinkLabel(
                        title: "Lottie by Airbnb", detail: "Animations · Apache License 2.0",
                        symbol: "wand.and.sparkles", color: .conceptPrimary)
                }
            }
            if let url = about.modelURL {
                Link(destination: url) {
                    AboutLinkLabel(
                        title: "Taycan 3D model by David_Holiday",
                        detail: "Sketchfab · Creative Commons Attribution 4.0",
                        symbol: "cube", color: .conceptInfo)
                }
            }
        } header: {
            Text("Credits").sectionTitle()
        } footer: {
            Text("Unofficial concept made for a job interview, not affiliated with Porsche.")
                .foregroundStyle(.companion)
                .frame(maxWidth: .infinity)
                .multilineTextAlignment(.center)
                .padding(.top, .spaceL)
        }
    }
}

private struct AboutLinkLabel: View {
    let title: LocalizedStringKey
    var detail: LocalizedStringKey?
    let symbol: String
    let color: Color

    var body: some View {
        HStack(spacing: .spaceS) {
            IconRow(title, detail: detail, symbol: symbol, color: color)
            Image(systemName: "arrow.up.right")
                .font(.footnote.weight(.semibold))
                .foregroundStyle(.tertiary)
                .accessibilityHidden(true)
        }
    }
}
