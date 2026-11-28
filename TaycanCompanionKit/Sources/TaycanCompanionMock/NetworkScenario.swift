import Foundation

public enum NetworkScenario: String, CaseIterable, Identifiable, Sendable {
    case normal, slow, offline, serverError

    public var id: String { rawValue }

    public struct Latencies: Sendable, Equatable {
        public static let standard = Latencies(normal: .milliseconds(300), slow: .seconds(3))
        public static let instant = Latencies(normal: .zero, slow: .zero)

        public let normal: Duration
        public let slow: Duration

        public init(normal: Duration, slow: Duration) {
            self.normal = normal
            self.slow = slow
        }

        func latency(for scenario: NetworkScenario) -> Duration {
            scenario == .slow ? slow : normal
        }
    }
}
