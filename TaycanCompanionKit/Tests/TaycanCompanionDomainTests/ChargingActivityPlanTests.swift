import Foundation
import TaycanCompanionDomain
import Testing

struct ChargingActivityPlanTests {
    func reading(_ phase: ChargingPhase, percent: Int = 78, at seconds: Double = 1000)
        -> ChargingReading
    {
        ChargingReading(
            session: ChargingSession(
                vehicleID: VehicleID("taycan-4s"), phase: phase,
                charge: StateOfCharge(percent: percent), limit: .default, charger: .homeAC,
                powerKW: 11, startedAt: Date(timeIntervalSince1970: 900),
                endsAt: Date(timeIntervalSince1970: 1560),
                readAt: Date(timeIntervalSince1970: seconds)),
            settings: ChargingSettings(), isFromCache: false)
    }

    @Test func chargingWithoutAnActivityStartsOne() {
        #expect(ChargingActivityPlan.next(current: nil, reading: reading(.charging)) == .start)
    }

    @Test func idleWithoutAnActivityKeepsNothing() {
        #expect(ChargingActivityPlan.next(current: nil, reading: reading(.idle)) == .keep)
    }

    @Test func newerChargingReadingUpdates() {
        let current = ChargingActivitySnapshot(reading: reading(.charging))
        let next = reading(.charging, percent: 79, at: 1100)
        #expect(ChargingActivityPlan.next(current: current, reading: next) == .update)
    }

    @Test func olderReadingNeverGoesBack() {
        let current = ChargingActivitySnapshot(reading: reading(.charging, percent: 79, at: 1100))
        let older = reading(.charging, percent: 78, at: 1000)
        #expect(ChargingActivityPlan.next(current: current, reading: older) == .keep)
    }

    @Test func sameReadingKeeps() {
        let current = ChargingActivitySnapshot(reading: reading(.charging))
        #expect(ChargingActivityPlan.next(current: current, reading: reading(.charging)) == .keep)
    }

    @Test(arguments: [ChargingPhase.completed, .interrupted, .idle, .scheduled])
    func anythingButChargingEndsTheActivity(phase: ChargingPhase) {
        let current = ChargingActivitySnapshot(reading: reading(.charging))
        #expect(
            ChargingActivityPlan.next(current: current, reading: reading(phase, at: 1100)) == .end)
    }

    @Test func datesAreUnixSeconds() {
        let snapshot = ChargingActivitySnapshot(reading: reading(.charging))
        #expect(snapshot.startedAt == 900)
        #expect(snapshot.endsAt == 1560)
        #expect(snapshot.updatedAt == 1000)
        #expect(snapshot.endDate == Date(timeIntervalSince1970: 1560))
    }

    @Test func registeredStopCommandRuns() async throws {
        let commands = ChargingCommands()
        let received = Received()
        commands.register { id in await received.set(id) }
        try await commands.stop(VehicleID("taycan-4s"))
        #expect(await received.value == VehicleID("taycan-4s"))
    }

    @Test func stopWithoutAHandlerFails() async {
        await #expect(throws: TaycanCompanionError.unexpected) {
            try await ChargingCommands().stop(VehicleID("taycan-4s"))
        }
    }
}

actor Received {
    var value: VehicleID?
    func set(_ id: VehicleID) { value = id }
}
