import Foundation
import TaycanCompanionDomain
import Testing

@testable import FeatureVehicle

@MainActor
struct VehicleModelTextTests {
    private func display(
        _ status: VehicleStatus, locale: String = "de_DE", vehicle: VehicleID? = nil
    ) async -> VehicleDisplay? {
        let reading = VehicleReading(status: status, isFromCache: false)
        let model = VehicleModel(
            repository: StubVehicleRepository(results: [status.vehicleID: .success(reading)]),
            savedSelection: status.vehicleID, remember: { _ in },
            locale: { Locale(identifier: locale) })
        await model.load()
        return model.display(at: VehicleFixtures.readAt)
    }

    @Test func taycanHeroAndChips() async throws {
        let display = try #require(await display(VehicleFixtures.taycan()))
        #expect(display.name == "Taycan 4S")
        #expect(display.fraction == 0.78)
        #expect(display.percent.contains("78"))
        #expect(display.chips.map(\.title) == ["Locked", "Plugged in"])
    }

    @Test func macanShowsUnlockedAndLowBatteryWithoutAPlugChip() async throws {
        let display = try #require(await display(VehicleFixtures.macan()))
        #expect(display.chips.map(\.title) == ["Unlocked", "Low battery"])
        #expect(display.chips.last?.symbol == "battery.25percent")
        #expect(display.chips.last?.tone == .warning)
    }

    @Test func chargingReplacesPluggedIn() async throws {
        let display = try #require(await display(VehicleFixtures.taycan(plug: .charging)))
        #expect(display.chips.map(\.title) == ["Locked", "Charging"])
    }

    @Test(arguments: [(20, true), (21, false)])
    func lowBatteryChipFollowsTheThreshold(percent: Int, shows: Bool) async throws {
        let display = try #require(await display(VehicleFixtures.taycan(percent: percent)))
        #expect(display.chips.contains { $0.id == "low" } == shows)
    }

    @Test func aMissingTireIsUnavailable() async throws {
        let display = try #require(await display(VehicleFixtures.macan()))
        let rearRight = try #require(display.tires.first { $0.id == "rearRight" })
        #expect(rearRight.value == "Unavailable")
        #expect(!rearRight.isAvailable)
        #expect(display.tires.filter(\.isAvailable).count == 3)
    }

    @Test func metricLocaleUsesKilometresCelsiusAndBar() async throws {
        let display = try #require(await display(VehicleFixtures.taycan(), locale: "de_DE"))
        #expect(display.range == "452 km")
        #expect(display.details.first { $0.id == "cabin" }?.value == "21 °C")
        #expect(display.details.first { $0.id == "odometer" }?.value == "12.480 km")
        #expect(display.tires.first?.value == "2,6 bar")
    }

    @Test func usLocaleUsesMilesFahrenheitAndPSI() async throws {
        let display = try #require(await display(VehicleFixtures.taycan(), locale: "en_US"))
        #expect(display.range == "281 mi")
        #expect(display.details.first { $0.id == "cabin" }?.value == "70°F")
        #expect(display.tires.first?.value == "38 psi")
    }

    @Test func voiceOverReadsTheHeroAsOneSentence() async throws {
        let display = try #require(await display(VehicleFixtures.taycan(), locale: "en_US"))
        #expect(
            display.accessibilityLabel
                == "Taycan 4S. Battery, 78 percent. Estimated range, 281 miles. Updated just now."
        )
    }
}
