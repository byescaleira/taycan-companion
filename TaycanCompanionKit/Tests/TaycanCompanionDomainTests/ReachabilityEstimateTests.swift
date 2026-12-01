import Foundation
import TaycanCompanionDomain
import Testing

struct ReachabilityEstimateTests {
    let chargers = [
        SamplePlaces.lleida, SamplePlaces.zaragoza, SamplePlaces.medinaceli, SamplePlaces.macanet,
    ]
    let madridStops = [
        (SamplePlaces.lleida, 165.0), (SamplePlaces.zaragoza, 305.0),
        (SamplePlaces.medinaceli, 460.0),
    ]

    func taycan(_ destination: Destination) -> ReachabilityEstimate {
        ReachabilityEstimate.make(
            charge: StateOfCharge(percent: 78), range: SamplePlaces.km(452),
            destination: destination,
            chargers: chargers, spec: SampleSpecs.taycan)
    }

    func macan(_ destination: Destination) -> ReachabilityEstimate {
        ReachabilityEstimate.make(
            charge: StateOfCharge(percent: 18), range: SamplePlaces.km(98),
            destination: destination,
            chargers: chargers, spec: SampleSpecs.macan)
    }

    @Test func taycanReachesSitgesWithSeventyPercent() {
        let estimate = taycan(SamplePlaces.destination("Sitges", 42))
        #expect(estimate.verdict == .reachable)
        #expect(estimate.arrivalPercent == 70)
    }

    @Test func taycanReachesValenciaWithSeventeenPercent() {
        let estimate = taycan(SamplePlaces.destination("Valencia", 350))
        #expect(estimate.verdict == .reachable)
        #expect(estimate.arrivalPercent == 17)
    }

    @Test func taycanStopsAtZaragozaForMadrid() throws {
        let estimate = taycan(SamplePlaces.destination("Madrid", 620, stops: madridStops))
        #expect(estimate.verdict == .stopNeeded)
        let stop = try #require(estimate.stop)
        #expect(stop.charger.id == SamplePlaces.zaragoza.id)
        #expect(stop.arrivalPercent == 25)
        #expect(stop.targetPercent == 65)
        let minutes = stop.chargingTime.seconds / 60
        #expect(minutes >= 7 && minutes <= 10)
        #expect(estimate.arrivalPercent == 10)
    }

    @Test func lisbonNeedsMoreThanOneStop() {
        let estimate = taycan(SamplePlaces.destination("Lisbon", 1250, stops: madridStops))
        #expect(estimate.verdict == .moreThanOneStop)
        #expect(estimate.stop == nil)
    }

    @Test func macanReachesSitgesAtTheReserveEdge() {
        let estimate = macan(SamplePlaces.destination("Sitges", 42))
        #expect(estimate.verdict == .reachable)
        #expect(estimate.arrivalPercent == 10)
    }

    @Test func macanIsTightToMontserrat() {
        let estimate = macan(SamplePlaces.destination("Montserrat", 62))
        #expect(estimate.verdict == .tight)
        #expect(estimate.arrivalPercent == 6)
    }

    @Test func macanMustChargeBeforeGirona() {
        let estimate = macan(
            SamplePlaces.destination("Girona", 102, stops: [(SamplePlaces.macanet, 70)]))
        #expect(estimate.verdict == .chargeFirst)
    }

    @Test func emptyBatteryOrRangeIsUnavailable() {
        let sitges = SamplePlaces.destination("Sitges", 42)
        let empty = ReachabilityEstimate.make(
            charge: StateOfCharge(percent: 0), range: SamplePlaces.km(0), destination: sitges,
            chargers: [], spec: SampleSpecs.taycan)
        let noRange = ReachabilityEstimate.make(
            charge: StateOfCharge(percent: 50), range: SamplePlaces.km(0), destination: sitges,
            chargers: [], spec: SampleSpecs.taycan)
        #expect(empty.verdict == .rangeUnavailable)
        #expect(noRange.verdict == .rangeUnavailable)
    }
}

struct ChargingCurveCapTests {
    func minutes(_ duration: Duration?) -> Double {
        (duration?.seconds ?? .nan) / 60
    }

    @Test func macanOnAHundredFiftyKilowattChargerTakesAboutTwentyFiveMinutes() {
        let time = minutes(
            ChargingCurve.duration(
                from: 18, to: 80, charger: .fastDC, spec: SampleSpecs.macan, capKW: 150))
        #expect(time >= 23 && time <= 27)
    }

    @Test func capAboveTheCarMaximumChangesNothing() {
        let capped = minutes(
            ChargingCurve.duration(
                from: 18, to: 80, charger: .fastDC, spec: SampleSpecs.macan, capKW: 300))
        #expect(capped.rounded(.up) == 18)
    }

    @Test func powerNeverPassesTheCap() {
        #expect(
            ChargingCurve.power(percent: 20, charger: .fastDC, spec: SampleSpecs.taycan, capKW: 150)
                == 150)
        #expect(ChargingCurve.power(percent: 20, charger: .fastDC, spec: SampleSpecs.taycan) == 320)
    }

    @Test func acChargerIsCappedByTheCar() {
        let sants = SamplePlaces.sants
        #expect(sants.capKW(for: SampleSpecs.macan) == 11)
        let time = minutes(sants.timeTo(80, from: 18, spec: SampleSpecs.macan))
        #expect(time.rounded(.up) == 5 * 60 + 22)
    }
}
