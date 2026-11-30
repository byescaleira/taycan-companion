import SwiftUI

public struct ProgressBar: View {
    private enum Source {
        case value(Double)
        case interval(ClosedRange<Date>)
    }

    private let source: Source
    private let color: Color

    public init(value: Double, color: Color) {
        source = .value(Self.clamped(value))
        self.color = color
    }

    public init(start: Date, end: Date, color: Color) {
        source = end > start ? .interval(start...end) : .value(1)
        self.color = color
    }

    nonisolated public static func clamped(_ value: Double) -> Double {
        value.isNaN ? 0 : min(max(value, 0), 1)
    }

    public var body: some View {
        switch source {
        case .value(let value):
            Gauge(value: value) {
                EmptyView()
            }
            .gaugeStyle(.linearCapacity)
            .tint(color)
            .labelsHidden()
        case .interval(let interval):
            ProgressView(timerInterval: interval, countsDown: false) {
                EmptyView()
            } currentValueLabel: {
                EmptyView()
            }
            .progressViewStyle(.linear)
            .tint(color)
            .labelsHidden()
        }
    }
}
