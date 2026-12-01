import SwiftUI

extension EnvironmentValues {
    @Entry public var screenDate: Date?
}

public struct ScreenTimeline<Content: View>: View {
    @Environment(\.screenDate) private var screenDate
    private let content: (Date) -> Content

    public init(@ViewBuilder content: @escaping (Date) -> Content) {
        self.content = content
    }

    public var body: some View {
        if let screenDate {
            content(screenDate)
        } else {
            TimelineView(.periodic(from: .now, by: 60)) { context in
                content(Self.date(fixed: nil, timeline: context.date))
            }
        }
    }

    nonisolated public static func date(fixed: Date?, timeline: Date) -> Date {
        fixed ?? timeline
    }
}
