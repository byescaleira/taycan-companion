import FeatureCore
import Foundation
import TaycanCompanionDomain

public struct ChargerRow: Identifiable, Equatable, Sendable {
    public let id: ChargerID
    public let name: String
    public let detail: String
    public let spots: String
    public let hasSpots: Bool
    public let symbol: String
    public let isFast: Bool
    public let accessibilityLabel: String
}

public struct ChargerSheetDisplay: Equatable, Sendable {
    public struct Line: Identifiable, Equatable, Sendable {
        public let id: String
        public let title: String
        public let value: String
        public let symbol: String
        public let isAvailable: Bool
    }

    public let name: String
    public let kind: String
    public let isFast: Bool
    public let lines: [Line]
    public let footer: String
}

extension MapModel {
    var text: MapText { MapText(locale: locale(), calendar: calendar) }

    public var rows: [ChargerRow] {
        chargers.map(row)
    }

    public func row(_ charger: PublicCharger) -> ChargerRow {
        let text = text
        let kind = text.kind(charger.kind)
        let power = text.power(charger.powerKW)
        var parts = [kind, power]
        if let origin {
            parts.append(text.distance(origin.distance(to: charger.coordinate), fraction: 1))
        }
        let detail = parts.joined(separator: " · ")
        let spots = text.spots(charger)
        return ChargerRow(
            id: charger.id, name: charger.name, detail: detail, spots: spots,
            hasSpots: charger.freeSpots != nil,
            symbol: charger.kind == .fastDC ? "bolt.fill" : "powerplug",
            isFast: charger.kind == .fastDC,
            accessibilityLabel: "\(charger.name), \(detail), \(spots)")
    }

    public func sheet(for charger: PublicCharger) -> ChargerSheetDisplay {
        let text = text
        let unavailable = String(appLocalized: "Unavailable")
        let spots =
            charger.freeSpots == nil
            ? unavailable : "\(text.spots(charger)) · \(text.time(charger.readAt))"
        var lines = [
            ChargerSheetDisplay.Line(
                id: "power", title: String(appLocalized: "Power"),
                value: text.power(charger.powerKW),
                symbol: "bolt", isAvailable: true),
            ChargerSheetDisplay.Line(
                id: "connectors", title: String(appLocalized: "Connectors"),
                value: charger.connectors.joined(separator: ", "), symbol: "powerplug",
                isAvailable: true),
            ChargerSheetDisplay.Line(
                id: "spots", title: String(appLocalized: "Free spots"), value: spots,
                symbol: "parkingsign", isAvailable: charger.freeSpots != nil),
        ]
        if let origin {
            lines.append(
                ChargerSheetDisplay.Line(
                    id: "distance", title: String(appLocalized: "Distance"),
                    value: text.distance(origin.distance(to: charger.coordinate), fraction: 1),
                    symbol: "car.side", isAvailable: true))
        }
        let eighty = eightyText(at: charger)
        lines.append(
            ChargerSheetDisplay.Line(
                id: "eighty", title: String(appLocalized: "Charge to 80%"),
                value: eighty ?? unavailable,
                symbol: "clock", isAvailable: eighty != nil))
        return ChargerSheetDisplay(
            name: charger.name, kind: text.kind(charger.kind), isFast: charger.kind == .fastDC,
            lines: lines, footer: cacheFooter ?? sampleFooter)
    }

    func eightyText(at charger: PublicCharger) -> String? {
        guard let vehicle = selectedVehicle, let percent = status?.status.charge.percent else {
            return nil
        }
        guard percent < 80 else { return String(appLocalized: "Already above 80%") }
        guard let time = charger.timeTo(80, from: Double(percent), spec: vehicle.spec) else {
            return nil
        }
        return String(appLocalized: "80% in \(text.duration(time)) here")
    }

    public var sampleFooter: String {
        String(appLocalized: "Sample chargers and destinations for this demo.")
    }

    public var cacheFooter: String? {
        guard isOffline, let readAt = map?.readAt else { return nil }
        return String(appLocalized: "Offline. Showing chargers from \(text.time(readAt))")
    }

    public var listFooter: String {
        if let cacheFooter { return cacheFooter }
        if refreshError != nil {
            return String(appLocalized: "Couldn't update chargers. Showing the last list.")
        }
        if filter == .fastDC, chargers.isEmpty {
            return String(appLocalized: "No fast chargers nearby. Choose All to see every charger.")
        }
        if filter == .fastDC, let total = map?.chargers.count {
            return String(appLocalized: "\(chargers.count) of \(total) chargers") + " · "
                + sampleFooter
        }
        return sampleFooter
    }

    public var banner: String? {
        if isOffline {
            return String(appLocalized: "The map needs a connection. Showing the list.")
        }
        if case .failed = phase, map == nil {
            return String(appLocalized: "Couldn't load chargers")
        }
        return nil
    }

    public var showsTryAgain: Bool {
        if case .failed = phase, map == nil { return true }
        return false
    }

    public static func filterTitle(_ filter: Filter) -> String {
        switch filter {
        case .all: String(appLocalized: "All")
        case .fastDC: String(appLocalized: "Fast (DC)")
        }
    }

    public static func layoutTitle(_ layout: Layout) -> String {
        switch layout {
        case .map: String(appLocalized: "Map")
        case .list: String(appLocalized: "List")
        }
    }
}

struct MapText {
    let locale: Locale
    let calendar: Calendar

    func kind(_ kind: PublicChargerKind) -> String {
        switch kind {
        case .fastDC: String(appLocalized: "Fast (DC)")
        case .ac: String(appLocalized: "AC")
        }
    }

    func power(_ kilowatts: Double) -> String {
        Measurement(value: kilowatts, unit: UnitPower.kilowatts).formatted(
            .measurement(
                width: .abbreviated, usage: .asProvided,
                numberFormatStyle: .number.precision(.fractionLength(0))
            ).locale(locale))
    }

    func spots(_ charger: PublicCharger) -> String {
        guard let free = charger.freeSpots else { return String(appLocalized: "Unavailable") }
        return String(appLocalized: "\(free) of \(charger.totalSpots) free")
    }

    func distance(_ value: Measurement<UnitLength>, fraction: Int) -> String {
        value.formatted(
            .measurement(
                width: .abbreviated, usage: .road,
                numberFormatStyle: .number.precision(.fractionLength(fraction))
            ).locale(locale))
    }

    func time(_ date: Date) -> String {
        var style = Date.FormatStyle(date: .omitted, time: .shortened, locale: locale)
        style.timeZone = calendar.timeZone
        return date.formatted(style)
    }

    func duration(_ duration: Duration) -> String {
        guard duration.seconds >= 60 else { return String(appLocalized: "Less than a minute") }
        let minutes = (duration.seconds / 60).rounded(.up)
        var style = Duration.UnitsFormatStyle(
            allowedUnits: [.hours, .minutes], width: .abbreviated)
        style.locale = locale
        return Duration.seconds(minutes * 60).formatted(style)
    }
}
