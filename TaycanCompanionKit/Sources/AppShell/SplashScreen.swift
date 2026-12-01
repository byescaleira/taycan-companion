import FeatureCore
import FeatureSettings
import Observation
import SwiftUI
import TaycanCompanionDesignSystem
import TaycanCompanionResource

@MainActor @Observable
public final class LaunchProgress {
    public enum Step: CaseIterable, Sendable {
        case database, content

        var status: LocalizedStringKey {
            switch self {
            case .database: "Preparing your data"
            case .content: "Loading your content"
            }
        }
    }

    public private(set) var finished: Set<Step> = []
    public private(set) var isDismissed = false

    public init() {}

    public var fraction: Double { Double(finished.count) / Double(Step.allCases.count) }
    public var isComplete: Bool { finished.count == Step.allCases.count }
    public var status: LocalizedStringKey {
        (Step.allCases.first { !finished.contains($0) } ?? .content).status
    }

    public func finish(_ step: Step) {
        finished.insert(step)
    }

    public func dismiss() {
        isDismissed = true
    }
}

public struct SplashScreen<Footer: View>: View {
    @Environment(SettingsModel.self) private var settings: SettingsModel?
    @Environment(\.appTint) private var appTint
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.materialTime) private var fixedTime
    @State private var ignition = IgnitionSequence()
    private let progress: Double?
    private let status: LocalizedStringKey?
    private let footer: Footer

    public init(
        progress: Double? = nil, status: LocalizedStringKey? = nil,
        @ViewBuilder footer: () -> Footer
    ) {
        self.progress = progress
        self.status = status
        self.footer = footer()
    }

    public var body: some View {
        VStack(spacing: .spaceL) {
            Spacer()
            if let crest = TaycanCompanionResourceImage.brand(TaycanCompanionResourceImage.crest) {
                crest
                    .resizable()
                    .scaledToFit()
                    .frame(height: .badgeXL * 2)
                    .clipShape(.rect(cornerRadius: .radiusL, style: .continuous))
                    .iconShadow()
                    .opacity(ignition.phase == .dark ? 0 : 1)
                    .animation(
                        reduceMotion ? nil : .easeIn(duration: IgnitionSequence.crestFade),
                        value: ignition.phase
                    )
                    .accessibilityHidden(true)
            } else {
                AppIconImage(icon: settings?.appIcon ?? .standard, size: .badgeXL * 2)
                    .iconShadow()
            }
            Text(verbatim: "Taycan Companion Concept")
                .font(.titleLarge)
            TimelineView(.animation(paused: ignition.phase != .sweeping)) { context in
                LightBar(
                    fraction: ignition.fraction(at: context.date), limit: nil,
                    state: ignition.phase == .lit ? .on : .pulsing, color: appTint)
            }
            .frame(maxWidth: .ring * 3)
            if let status {
                Text(status)
                    .font(.footnote)
                    .foregroundStyle(.companion)
                    .contentTransition(.opacity)
            }
            Spacer()
            Text("Unofficial concept made for a job interview, not affiliated with Porsche.")
                .font(.footnote)
                .foregroundStyle(.companion)
                .multilineTextAlignment(.center)
            footer
        }
        .padding(.spaceInset)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(.groupedBackground)
        .contentShape(.rect)
        .onTapGesture { ignition.cut() }
        .task { await ignition.run(reduceMotion: reduceMotion || fixedTime != nil) }
        .sensoryFeedback(.impact(weight: .light), trigger: ignition.phase == .sweeping)
        .sensoryFeedback(.success, trigger: ignition.phase == .lit)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Opening Taycan Companion Concept")
    }
}

extension SplashScreen where Footer == EmptyView {
    public init(progress: Double? = nil, status: LocalizedStringKey? = nil) {
        self.init(progress: progress, status: status) { EmptyView() }
    }
}
