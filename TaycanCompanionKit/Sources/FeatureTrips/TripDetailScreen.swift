import FeatureCore
import SwiftUI
import TaycanCompanionDesignSystem
import TaycanCompanionDomain

public struct TripDetailScreen: View {
    private let display: TripDetailDisplay

    public init(trip: Trip, cachedAt: Date?) {
        display = TripsModel.detail(trip, cachedAt: cachedAt)
    }

    public var body: some View {
        AdaptiveList {
            Section {
                ForEach(display.lines) { line in
                    AdaptiveRow(spacing: .spaceM) {
                        Label {
                            Text(line.title)
                        } icon: {
                            Image(systemName: line.symbol)
                                .foregroundStyle(Color.conceptContrastMedium)
                                .accessibilityHidden(true)
                        }
                        Spacer(minLength: .spaceS)
                        Text(line.value)
                            .foregroundStyle(
                                line.isAvailable ? Color.companion : Color.conceptWarning)
                    }
                    .accessibilityElement(children: .combine)
                }
            } header: {
                Text(display.date).sectionTitle()
            } footer: {
                if let footer = display.footer {
                    Text(footer)
                }
            }
        }
        .navigationTitle(display.title)
        .navigationBarTitleDisplayMode(.inline)
    }
}
