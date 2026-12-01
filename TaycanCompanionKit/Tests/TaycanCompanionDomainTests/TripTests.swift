import Foundation
import TaycanCompanionDomain
import Testing

enum SampleTrips {
    static func trip(_ kilometers: Double, _ energy: Double?, _ id: String = UUID().uuidString)
        -> Trip
    {
        Trip(
            id: TripID(id), vehicleID: VehicleID("taycan-4s"), origin: "Home",
            destination: "Office",
            startedAt: SamplePlaces.readAt, endedAt: SamplePlaces.readAt.addingTimeInterval(1920),
            distance: SamplePlaces.km(kilometers), energyKWh: energy, startPercent: 82,
            endPercent: 78)
    }

    static let taycan = [
        trip(18.4, 3.9), trip(19.0, 3.7), trip(42.0, 8.6), trip(41.6, 8.1), trip(102.0, 21.4),
        trip(101.4, 20.9), trip(61.8, 13.6), trip(62.0, 12.2),
    ]
    static let macan = [
        trip(6.2, 1.4), trip(6.0, 1.2), trip(24.5, 4.6), trip(24.8, 4.9), trip(21.0, 4.0),
        trip(15.3, nil),
    ]
}

struct TripTests {
    @Test func consumptionIsEnergyPerHundredKilometers() throws {
        let value = try #require(SampleTrips.trip(18.4, 3.9).consumptionKWhPer100Km)
        #expect((value * 10).rounded() / 10 == 21.2)
    }

    @Test func missingEnergyOrZeroDistanceHasNoConsumption() {
        #expect(SampleTrips.trip(15.3, nil).consumptionKWhPer100Km == nil)
        #expect(SampleTrips.trip(0, 1).consumptionKWhPer100Km == nil)
    }

    @Test func durationComesFromTheTimes() {
        #expect(SampleTrips.trip(18.4, 3.9).duration == .seconds(1920))
    }
}

struct TripSummaryTests {
    @Test func taycanAveragesTwentyPointSix() throws {
        let summary = TripSummary.make(trips: SampleTrips.taycan)
        #expect(summary.count == 8)
        #expect((summary.distance.value * 10).rounded() / 10 == 448.2)
        let average = try #require(summary.averageKWhPer100Km)
        #expect((average * 10).rounded() / 10 == 20.6)
    }

    @Test func macanAveragesOnlyTripsWithEnergy() throws {
        let summary = TripSummary.make(trips: SampleTrips.macan)
        #expect(summary.count == 6)
        #expect((summary.distance.value * 10).rounded() / 10 == 97.8)
        let average = try #require(summary.averageKWhPer100Km)
        #expect((average * 10).rounded() / 10 == 19.5)
    }

    @Test func emptyListHasNoAverage() {
        let summary = TripSummary.make(trips: [])
        #expect(summary.count == 0)
        #expect(summary.averageKWhPer100Km == nil)
    }
}
