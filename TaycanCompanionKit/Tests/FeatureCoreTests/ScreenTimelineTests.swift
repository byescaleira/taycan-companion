import FeatureCore
import Foundation
import SwiftUI
import Testing

struct ScreenTimelineTests {
    @Test func fixedDateWinsOverTheTimeline() {
        let fixed = Date(timeIntervalSince1970: 1_800_000_000)
        let timeline = Date(timeIntervalSince1970: 1_900_000_000)
        #expect(ScreenTimeline<EmptyView>.date(fixed: fixed, timeline: timeline) == fixed)
    }

    @Test func withoutAFixedDateTheTimelineDateIsUsed() {
        let timeline = Date(timeIntervalSince1970: 1_900_000_000)
        #expect(ScreenTimeline<EmptyView>.date(fixed: nil, timeline: timeline) == timeline)
    }

    @Test func theEnvironmentStartsWithoutAFixedDate() {
        #expect(EnvironmentValues().screenDate == nil)
    }
}
