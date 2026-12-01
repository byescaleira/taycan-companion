import Foundation
import Testing

@testable import AppShell

@MainActor
@Suite(.serialized)
struct IgnitionSequenceTests {
    init() {
        IgnitionSequence.resetSession()
    }

    @Test func sweepsThenLights() async {
        let ignition = IgnitionSequence(sleep: { _ in })
        let start = Date(timeIntervalSince1970: 0)
        await ignition.run(reduceMotion: false, now: start)
        #expect(ignition.phase == .lit)
        #expect(ignition.fraction(at: start) == 1)
    }

    @Test func fractionGrowsDuringTheSweep() async {
        let ignition = IgnitionSequence(sleep: { _ in try await Task.sleep(for: .seconds(60)) })
        let start = Date(timeIntervalSince1970: 0)
        let task = Task { await ignition.run(reduceMotion: false, now: start) }
        while ignition.phase != .sweeping { await Task.yield() }
        #expect(ignition.fraction(at: start) == 0)
        #expect(abs(ignition.fraction(at: start.addingTimeInterval(0.4)) - 0.5) < 0.001)
        #expect(ignition.fraction(at: start.addingTimeInterval(2)) == 1)
        ignition.cut()
        #expect(ignition.phase == .lit)
        task.cancel()
    }

    @Test func reduceMotionLightsAtOnce() async {
        let ignition = IgnitionSequence(sleep: { _ in Issue.record("should not sleep") })
        await ignition.run(reduceMotion: true)
        #expect(ignition.phase == .lit)
    }

    @Test func runsOncePerSession() async {
        await IgnitionSequence(sleep: { _ in }).run(reduceMotion: false)
        let second = IgnitionSequence(sleep: { _ in Issue.record("should not sweep again") })
        await second.run(reduceMotion: false)
        #expect(second.phase == .lit)
        #expect(second.startedAt == nil)
    }
}
