import Foundation
import Observation

@MainActor @Observable
public final class IgnitionSequence {
    public enum Phase: Sendable {
        case dark, sweeping, lit
    }

    public static let sweep: Duration = .milliseconds(800)
    public static let crestFade: TimeInterval = 0.4
    private static var hasRunThisSession = false

    public private(set) var phase: Phase = .dark
    public private(set) var startedAt: Date?
    @ObservationIgnored private let sleep: @Sendable (Duration) async throws -> Void

    public init(
        sleep: @escaping @Sendable (Duration) async throws -> Void = {
            try await Task.sleep(for: $0)
        }
    ) {
        self.sleep = sleep
    }

    public func run(reduceMotion: Bool, now: Date = Date()) async {
        guard phase == .dark else { return }
        if reduceMotion || Self.hasRunThisSession {
            phase = .lit
            Self.hasRunThisSession = true
            return
        }
        Self.hasRunThisSession = true
        startedAt = now
        phase = .sweeping
        try? await sleep(Self.sweep)
        cut()
    }

    public func cut() {
        phase = .lit
    }

    public func fraction(at date: Date) -> Double {
        switch phase {
        case .dark: return 0
        case .lit: return 1
        case .sweeping:
            guard let startedAt else { return 0 }
            let total =
                Double(Self.sweep.components.attoseconds) / 1e18
                + Double(Self.sweep.components.seconds)
            return min(max(date.timeIntervalSince(startedAt) / total, 0), 1)
        }
    }

    static func resetSession() {
        hasRunThisSession = false
    }
}
