import Foundation

public struct ChargeStop: Hashable, Sendable {
    public let charger: PublicCharger
    public let distanceFromStart: Measurement<UnitLength>
    public let arrivalPercent: Int
    public let targetPercent: Int
    public let chargingTime: Duration

    public init(
        charger: PublicCharger, distanceFromStart: Measurement<UnitLength>, arrivalPercent: Int,
        targetPercent: Int, chargingTime: Duration
    ) {
        self.charger = charger
        self.distanceFromStart = distanceFromStart
        self.arrivalPercent = arrivalPercent
        self.targetPercent = targetPercent
        self.chargingTime = chargingTime
    }
}

public struct ReachabilityEstimate: Hashable, Sendable {
    public enum Verdict: Hashable, Sendable {
        case reachable, tight, stopNeeded, chargeFirst, moreThanOneStop, rangeUnavailable
    }

    public static let reservePercent = 10.0

    public let verdict: Verdict
    public let arrivalPercent: Int?
    public let stop: ChargeStop?

    public init(verdict: Verdict, arrivalPercent: Int?, stop: ChargeStop?) {
        self.verdict = verdict
        self.arrivalPercent = arrivalPercent
        self.stop = stop
    }

    public static func make(
        charge: StateOfCharge, range: Measurement<UnitLength>, destination: Destination,
        chargers: [PublicCharger], spec: VehicleSpec
    ) -> ReachabilityEstimate {
        let rangeKm = range.converted(to: .kilometers).value
        guard charge.percent > 0, rangeKm > 0 else {
            return ReachabilityEstimate(verdict: .rangeUnavailable, arrivalPercent: nil, stop: nil)
        }
        let kmPerPercent = rangeKm / Double(charge.percent)
        let start = Double(charge.percent)
        let total = destination.roadDistance.converted(to: .kilometers).value
        let arrival = start - total / kmPerPercent
        if arrival >= reservePercent {
            return ReachabilityEstimate(
                verdict: .reachable, arrivalPercent: clampedPercent(arrival), stop: nil)
        }
        if arrival >= 0 {
            return ReachabilityEstimate(
                verdict: .tight, arrivalPercent: clampedPercent(arrival), stop: nil)
        }
        return withStop(
            start: start, kmPerPercent: kmPerPercent, total: total, destination: destination,
            chargers: chargers, spec: spec)
    }

    private static func withStop(
        start: Double, kmPerPercent: Double, total: Double, destination: Destination,
        chargers: [PublicCharger], spec: VehicleSpec
    ) -> ReachabilityEstimate {
        let byID = Dictionary(chargers.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
        let candidates = destination.stops.compactMap { stop -> (RouteCharger, PublicCharger)? in
            guard let charger = byID[stop.chargerID] else { return nil }
            let kilometers = stop.distanceFromStart.converted(to: .kilometers).value
            guard kilometers < total, start - kilometers / kmPerPercent >= reservePercent else {
                return nil
            }
            return (stop, charger)
        }
        let best = candidates.max {
            $0.0.distanceFromStart.converted(to: .kilometers).value
                < $1.0.distanceFromStart.converted(to: .kilometers).value
        }
        guard let (route, charger) = best else {
            return ReachabilityEstimate(verdict: .chargeFirst, arrivalPercent: nil, stop: nil)
        }
        let stopKm = route.distanceFromStart.converted(to: .kilometers).value
        let arrivalAtStop = start - stopKm / kmPerPercent
        let leg = (total - stopKm) / kmPerPercent
        let target = (reservePercent + leg).rounded(.up)
        guard target <= 100 else {
            return ReachabilityEstimate(verdict: .moreThanOneStop, arrivalPercent: nil, stop: nil)
        }
        let time = charger.timeTo(target, from: arrivalAtStop, spec: spec) ?? .zero
        let minutes = (time.seconds / 60).rounded(.up)
        let stop = ChargeStop(
            charger: charger, distanceFromStart: route.distanceFromStart,
            arrivalPercent: clampedPercent(arrivalAtStop), targetPercent: Int(target),
            chargingTime: .seconds(minutes * 60))
        return ReachabilityEstimate(
            verdict: .stopNeeded, arrivalPercent: clampedPercent(target - leg), stop: stop)
    }

    private static func clampedPercent(_ value: Double) -> Int {
        Int(min(max(value.rounded(.down), 0), 100))
    }
}
