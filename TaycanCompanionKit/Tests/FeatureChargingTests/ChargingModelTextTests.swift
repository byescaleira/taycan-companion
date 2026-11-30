import FeatureCharging
import Foundation
import TaycanCompanionDomain
import Testing

@MainActor
struct ChargingModelTextTests {
    func loaded(
        _ reading: ChargingReading, saved: VehicleID? = nil, speed: ChargingSpeed = .realTime,
        locale: String = "en_US", now: Date = ChargingFixtures.now
    ) async -> ChargingModel {
        let repository = StubChargingRepository(readings: [
            reading.session.vehicleID: .success(reading)
        ])
        let model = makeModel(
            repository: repository, saved: saved ?? reading.session.vehicleID, speed: speed,
            now: now, locale: Locale(identifier: locale))
        await model.load()
        return model
    }

    @Test func pluggedInHeroOffersToStart() async throws {
        let display = try #require(await loaded(ChargingFixtures.reading()).display())
        #expect(display.percent == "78%")
        #expect(display.fraction == 0.78)
        #expect(display.limit == "Limit 80%")
        #expect(display.status == "Plugged in · Home (11 kW)")
        #expect(spaced(display.headline) == "Charges to 80% in 11 min")
        #expect(display.action == .start(isEnabled: true))
    }

    @Test func chargingHeroShowsTimeToFullPowerAndEnergy() async throws {
        let display = try #require(await loaded(ChargingFixtures.charging).display())
        #expect(spaced(display.headline) == "Full in 11 min · 10:11 AM")
        #expect(display.rows.first { $0.id == "power" }?.value == "11 kW")
        #expect(display.rows.first { $0.id == "energy" }?.value == "0.0 kWh")
        #expect(display.action == .stop(isEnabled: true))
    }

    @Test func missingPowerIsUnavailable() async throws {
        let reading = ChargingFixtures.reading(
            phase: .charging, power: nil, energy: 0, startedAt: ChargingFixtures.now,
            endsAt: ChargingFixtures.now.addingTimeInterval(600))
        let display = try #require(await loaded(reading).display())
        let power = try #require(display.rows.first { $0.id == "power" })
        #expect(power.value == "Unavailable")
        #expect(!power.isAvailable)
    }

    @Test func missingChargerMakesTheEstimateUnavailable() async throws {
        let display = try #require(await loaded(ChargingFixtures.reading(charger: nil)).display())
        #expect(spaced(display.headline) == "Unavailable")
    }

    @Test func completedShowsTheResult() async throws {
        let reading = ChargingFixtures.reading(
            phase: .completed, percent: 80, energy: 1.94, startedAt: ChargingFixtures.now,
            endsAt: ChargingFixtures.now.addingTimeInterval(10.58 * 60))
        let model = await loaded(reading, now: ChargingFixtures.date(29, 10, 30))
        let display = try #require(model.display())
        #expect(spaced(display.headline) == "Charged to 80% at 10:11 AM")
        #expect(display.result == "1.9 kWh added in 11 min")
        #expect(display.action == .start(isEnabled: false))
        #expect(model.footer == "Already at the 80% limit.")
    }

    @Test func completedWithoutEnergyIsUnavailable() async throws {
        let reading = ChargingFixtures.reading(
            phase: .completed, percent: 80, energy: nil, startedAt: ChargingFixtures.now,
            endsAt: ChargingFixtures.now.addingTimeInterval(600))
        let display = try #require(await loaded(reading).display())
        #expect(display.rows.first { $0.id == "energy" }?.value == "Unavailable")
    }

    @Test func interruptedExplainsWhy() async throws {
        let reading = ChargingFixtures.reading(
            phase: .interrupted, percent: 79, charger: .unplugged, energy: 0.9,
            startedAt: ChargingFixtures.now)
        let model = await loaded(reading)
        #expect(!model.isUnplugged)
        #expect(model.display()?.headline == "Charging stopped. The car was unplugged.")
    }

    @Test func macanFastChargerChargesInEighteenMinutes() async throws {
        let reading = ChargingFixtures.reading(
            ChargingFixtures.macanID, percent: 18, charger: .fastDC)
        let display = try #require(await loaded(reading).display())
        #expect(spaced(display.headline) == "Charges to 80% in 18 min")
    }

    @Test func macanAtHomeTakesFiveHoursTwentyTwo() async throws {
        let reading = ChargingFixtures.reading(
            ChargingFixtures.macanID, percent: 18, charger: .homeAC)
        let display = try #require(await loaded(reading).display())
        #expect(spaced(display.headline) == "Charges to 80% in 5 hr, 22 min")
    }

    @Test func fastSpeedDividesTheTimeBySixty() async throws {
        let reading = ChargingFixtures.reading(
            ChargingFixtures.macanID, percent: 18, charger: .homeAC)
        let display = try #require(await loaded(reading, speed: .fast).display())
        #expect(spaced(display.headline) == "Charges to 80% in 6 min")
    }

    @Test func germanUsesTwentyFourHourTime() async throws {
        let display = try #require(
            await loaded(ChargingFixtures.charging, locale: "de_DE").display())
        #expect(display.headline.contains("10:11"))
        #expect(!display.headline.contains("AM"))
        #expect(display.rows.first { $0.id == "power" }?.value == "11 kW")
    }

    @Test func voiceOverReadsTheHeroAsOneSentence() async throws {
        let display = try #require(await loaded(ChargingFixtures.charging).display())
        #expect(
            spaced(display.accessibilityLabel)
                == "Taycan 4S. Charging, 78 percent. Limit 80 percent. Full in 11 minutes, at 10:11 AM."
        )
    }
}
