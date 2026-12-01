import FeatureCore
import Foundation
import TaycanCompanionDomain

public struct DestinationRow: Identifiable, Equatable, Sendable {
    public let id: DestinationID
    public let title: String
}

public struct ReachDisplay: Equatable, Sendable {
    public enum Tone: Equatable, Sendable {
        case success, warning, neutral
    }

    public struct Stop: Equatable, Sendable {
        public let chargerID: ChargerID
        public let title: String
        public let arrival: String
        public let charge: String
    }

    public let destination: String
    public let verdict: String
    public let symbol: String
    public let tone: Tone
    public let detail: String
    public let stop: Stop?
    public let offersTryAgain: Bool
    public let footer: String
    public let cacheLabel: String?
}

extension MapModel {
    public var destinationRows: [DestinationRow] {
        (map?.sortedDestinations ?? []).map {
            DestinationRow(
                id: $0.id, title: "\($0.name) · \(text.distance($0.roadDistance, fraction: 0))")
        }
    }

    public func estimate(for destination: Destination) -> ReachabilityEstimate? {
        guard let vehicle = selectedVehicle else { return nil }
        guard let status = status?.status else {
            return ReachabilityEstimate(verdict: .rangeUnavailable, arrivalPercent: nil, stop: nil)
        }
        return ReachabilityEstimate.make(
            charge: status.charge, range: status.estimatedRange, destination: destination,
            chargers: map?.chargers ?? [], spec: vehicle.spec)
    }

    public func reach(for id: DestinationID) -> ReachDisplay? {
        guard let destination = map?.destinations.first(where: { $0.id == id }),
            let estimate = estimate(for: destination)
        else { return nil }
        let text = text
        let distance = text.distance(destination.roadDistance, fraction: 0)
        let arrival = estimate.arrivalPercent.map {
            String(appLocalized: "\($0)% on arrival")
        }
        let footer = String(
            appLocalized:
                "Keeps a 10% reserve. Uses the car's estimated range, the same as on Vehicle.")
        let cacheLabel =
            (status?.isFromCache ?? false)
            ? status.map {
                String(appLocalized: "Based on the reading from \(text.time($0.status.readAt))")
            }
            : nil
        func display(
            _ verdict: String, _ symbol: String, _ tone: ReachDisplay.Tone, _ detail: String,
            stop: ReachDisplay.Stop? = nil, tryAgain: Bool = false
        ) -> ReachDisplay {
            ReachDisplay(
                destination: destination.name, verdict: verdict, symbol: symbol, tone: tone,
                detail: detail, stop: stop, offersTryAgain: tryAgain, footer: footer,
                cacheLabel: cacheLabel)
        }
        switch estimate.verdict {
        case .reachable:
            return display(
                String(appLocalized: "Reachable"), "checkmark.circle", .success,
                "\(arrival ?? "") · \(distance)")
        case .tight:
            return display(
                String(appLocalized: "Tight"), "exclamationmark.triangle", .warning,
                "\(arrival ?? "") · \(distance)")
        case .stopNeeded:
            let stop = estimate.stop.map { stop in
                ReachDisplay.Stop(
                    chargerID: stop.charger.id,
                    title:
                        "\(stop.charger.name) · \(text.distance(stop.distanceFromStart, fraction: 0))",
                    arrival: String(appLocalized: "Arrive with \(stop.arrivalPercent)%"),
                    charge: String(
                        appLocalized:
                            "Charge to \(stop.targetPercent)% · \(text.duration(stop.chargingTime))"
                    ))
            }
            return display(
                String(appLocalized: "Charging stop needed"), "bolt.car", .warning,
                "\(arrival ?? "") · \(distance)", stop: stop)
        case .chargeFirst:
            return display(
                String(appLocalized: "Charge before you leave"), "powerplug", .warning,
                String(appLocalized: "No fast charger on the way is in reach with a 10% reserve."))
        case .moreThanOneStop:
            return display(
                String(appLocalized: "Needs more than one stop"), "signpost.right", .warning,
                String(appLocalized: "This demo plans one charging stop."))
        case .rangeUnavailable:
            return display(
                String(appLocalized: "Range unavailable"), "questionmark.circle", .neutral,
                String(appLocalized: "The car's range couldn't be read."), tryAgain: true)
        }
    }

    public var reachPoints: [Coordinate] {
        guard let destination else { return [] }
        var points = [destination.coordinate]
        if let origin { points.append(origin) }
        if let stop = estimate(for: destination)?.stop { points.append(stop.charger.coordinate) }
        return points
    }

    public var reachStop: PublicCharger? {
        guard let destination else { return nil }
        return estimate(for: destination)?.stop?.charger
    }
}
