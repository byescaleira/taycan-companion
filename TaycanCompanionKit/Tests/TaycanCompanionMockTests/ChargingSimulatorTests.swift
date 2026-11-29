import Foundation
import TaycanCompanionDomain
import Testing

@testable import TaycanCompanionMock

struct ChargingSimulatorTests {
    let taycan = VehicleID("taycan-4s")
    let macan = VehicleID("macan-4-electric")
    let start = Date(timeIntervalSince1970: 1_795_946_400)

    let calendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "America/New_York") ?? .gmt
        return calendar
    }()

    func minutes(_ value: Double) -> Date { start.addingTimeInterval(value * 60) }

    @Test func seedsTheSampleCarsFromTheFixtures() async throws {
        let simulator = ChargingSimulator()
        let (taycanSession, settings) = try await simulator.session(for: taycan, at: start)
        let (macanSession, _) = try await simulator.session(for: macan, at: start)
        #expect(taycanSession.charge.percent == 78)
        #expect(taycanSession.charger == .homeAC)
        #expect(taycanSession.phase == .idle)
        #expect(settings.limit == .default)
        #expect(macanSession.charge.percent == 18)
        #expect(macanSession.charger == .unplugged)
    }

    @Test func chargingAdvancesAlongTheCurve() async throws {
        let simulator = ChargingSimulator()
        let (started, _) = try await simulator.start(taycan, at: start)
        #expect(started.phase == .charging)
        #expect(started.powerKW == 11)
        let (later, _) = try await simulator.session(for: taycan, at: minutes(6))
        #expect(later.charge.percent == 79)
        #expect(later.phase == .charging)
    }

    @Test func chargingStopsAtTheLimit() async throws {
        let simulator = ChargingSimulator()
        _ = try await simulator.start(taycan, at: start)
        let (done, _) = try await simulator.session(for: taycan, at: minutes(30))
        #expect(done.phase == .completed)
        #expect(done.charge.percent == 80)
        let endsAt = try #require(done.endsAt)
        #expect((endsAt.timeIntervalSince(start) / 60).rounded(.up) == 11)
        #expect(abs((done.energyAddedKWh ?? 0) - 1.94) < 0.01)
    }

    @Test func stoppingKeepsTheChargeReached() async throws {
        let simulator = ChargingSimulator()
        _ = try await simulator.start(taycan, at: start)
        let (stopped, _) = try await simulator.stop(taycan, at: minutes(6))
        #expect(stopped.phase == .idle)
        #expect(stopped.charge.percent == 79)
    }

    @Test func unpluggingInterruptsTheCharge() async throws {
        let simulator = ChargingSimulator()
        _ = try await simulator.start(taycan, at: start)
        await simulator.setCharger(.unplugged, for: taycan, at: minutes(6))
        let (session, _) = try await simulator.session(for: taycan, at: minutes(7))
        #expect(session.phase == .interrupted)
        #expect(session.charge.percent == 79)
        #expect(!session.isPlugged)
    }

    @Test func unpluggedCarCannotStart() async {
        let simulator = ChargingSimulator()
        await #expect(throws: TaycanCompanionError.notPluggedIn) {
            try await simulator.start(macan, at: start)
        }
    }

    @Test func carAtTheLimitCannotStart() async throws {
        let simulator = ChargingSimulator()
        _ = try await simulator.start(taycan, at: start)
        _ = try await simulator.session(for: taycan, at: minutes(30))
        await #expect(throws: TaycanCompanionError.atLimit(80)) {
            try await simulator.start(taycan, at: minutes(31))
        }
    }

    @Test func invalidLimitIsRejected() async {
        let simulator = ChargingSimulator()
        await #expect(throws: TaycanCompanionError.invalidLimit) {
            try await simulator.save(limitPercent: 82, departure: nil, for: taycan, at: start)
        }
    }

    @Test func scheduleStartsTheChargeByItself() async throws {
        let simulator = ChargingSimulator(calendar: calendar)
        let evening = try #require(
            calendar.date(from: DateComponents(year: 2026, month: 11, day: 29, hour: 22)))
        await simulator.setCharger(.homeAC, for: macan, at: evening)
        let (scheduled, _) = try await simulator.save(
            limitPercent: 80, departure: DepartureSchedule(hour: 7, minute: 30, isEnabled: true),
            for: macan, at: evening)
        #expect(scheduled.phase == .scheduled)
        let beforeStart = evening.addingTimeInterval(3 * 3600 + 52 * 60)
        let (waiting, _) = try await simulator.session(for: macan, at: beforeStart)
        #expect(waiting.phase == .scheduled)
        let afterStart = evening.addingTimeInterval(3 * 3600 + 54 * 60)
        let (charging, _) = try await simulator.session(for: macan, at: afterStart)
        #expect(charging.phase == .charging)
    }

    @Test func fastSpeedChargesSixtyTimesFaster() async throws {
        let simulator = ChargingSimulator()
        await simulator.setCharger(.homeAC, for: macan, at: start)
        await simulator.setSpeed(.fast, at: start)
        let (started, _) = try await simulator.start(macan, at: start)
        let endsAt = try #require(started.endsAt)
        #expect((endsAt.timeIntervalSince(start) / 60).rounded(.up) == 6)
    }

    @Test func stateSurvivesARelaunch() async throws {
        let folder = FileManager.default.temporaryDirectory.appending(path: UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: folder) }
        _ = try await ChargingSimulator(folder: folder).start(taycan, at: start)
        let (session, _) = try await ChargingSimulator(folder: folder).session(
            for: taycan, at: minutes(6))
        #expect(session.phase == .charging)
        #expect(session.charge.percent == 79)
    }
}
