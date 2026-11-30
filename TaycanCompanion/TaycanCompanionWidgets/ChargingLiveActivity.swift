import ActivityKit
import SwiftUI
import TaycanCompanionDesignSystem
import TaycanCompanionDomain
import WidgetKit

struct ChargingLiveActivity: Widget {
    static let link = URL(string: "taycancompanion://charging")

    var body: some WidgetConfiguration {
        ActivityConfiguration(for: ChargingActivityAttributes.self) { context in
            ChargingLockScreenView(
                attributes: context.attributes, state: context.state, isStale: context.isStale
            )
            .widgetURL(Self.link)
        } dynamicIsland: { context in
            DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    ChargingPercentText(state: context.state)
                        .font(.amountTitle)
                }
                DynamicIslandExpandedRegion(.trailing) {
                    ChargingRemainingText(state: context.state)
                        .font(.rowTitle)
                }
                DynamicIslandExpandedRegion(.bottom) {
                    ChargingIslandBottom(
                        attributes: context.attributes, state: context.state,
                        isStale: context.isStale)
                }
            } compactLeading: {
                Image(systemName: "bolt.fill")
                    .foregroundStyle(Color.conceptSuccess)
                    .accessibilityHidden(true)
            } compactTrailing: {
                ChargingPercentText(state: context.state)
                    .foregroundStyle(Color.conceptSuccess)
            } minimal: {
                Image(systemName: "bolt.fill")
                    .foregroundStyle(Color.conceptSuccess)
                    .accessibilityLabel(Text("Charging"))
            }
            .widgetURL(Self.link)
            .keylineTint(Color.conceptSuccess)
        }
    }
}
