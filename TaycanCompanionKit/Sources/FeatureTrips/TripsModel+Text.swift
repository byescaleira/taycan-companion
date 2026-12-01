import FeatureCore
import Foundation
import TaycanCompanionDomain

public struct TripsDisplay: Equatable, Sendable {
    public struct Row: Identifiable, Equatable, Sendable {
        public let id: TripID
        public let title: String
        public let date: String
        public let detail: String
        public let consumption: Double?
        public let accessibilityLabel: String
    }

    public let average: String
    public let totals: String
    public let averageValue: Double?
    public let unit: String
    public let rows: [Row]
    public let accessibilityLabel: String
}

public struct TripDetailDisplay: Equatable, Sendable {
    public struct Line: Identifiable, Equatable, Sendable {
        public let id: String
        public let title: String
        public let value: String
        public let symbol: String
        public let isAvailable: Bool
    }

    public let title: String
    public let date: String
    public let lines: [Line]
    public let footer: String?
}

extension TripsModel {
    public func display() -> TripsDisplay? {
        guard reading != nil else { return nil }
        return TripsText(locale: locale(), calendar: calendar, now: now()).display(trips)
    }

    public var footer: String? {
        let text = TripsText(locale: locale(), calendar: calendar, now: now())
        if isOffline, let readAt = reading?.readAt { return text.offline(readAt) }
        if refreshError != nil {
            return String(appLocalized: "Couldn't update trips. Showing the last list.")
        }
        return nil
    }

    public static func detail(
        _ trip: Trip, cachedAt: Date?, locale: Locale = .app, calendar: Calendar = .current,
        now: Date = Date()
    ) -> TripDetailDisplay {
        TripsText(locale: locale, calendar: calendar, now: now).detail(trip, cachedAt: cachedAt)
    }
}

struct TripsText {
    let locale: Locale
    let calendar: Calendar
    let now: Date

    var usesMiles: Bool { locale.measurementSystem != .metric }
    var milesPerKilometer: Double { 1 / 1.609_344 }

    func display(_ trips: [Trip]) -> TripsDisplay {
        let summary = TripSummary.make(trips: trips)
        let average = summary.averageKWhPer100Km.map(perUnit)
        let averageText = average.map(consumption) ?? String(appLocalized: "Unavailable")
        let distanceText = distance(summary.distance, fraction: 0)
        let count = String(appLocalized: "\(summary.count) trips")
        let totals = "\(distanceText) · \(count)"
        let spokenAverage = average.map(spokenConsumption) ?? String(appLocalized: "Unavailable")
        let wide = distance(summary.distance, fraction: 0, width: .wide)
        let spoken =
            String(appLocalized: "Average consumption, \(spokenAverage).") + " "
            + String(appLocalized: "\(wide) in \(count), last 30 days.")
        return TripsDisplay(
            average: averageText, totals: totals, averageValue: average,
            unit: usesMiles ? "kWh/100 mi" : "kWh/100 km", rows: trips.map(row),
            accessibilityLabel: spoken)
    }

    func row(_ trip: Trip) -> TripsDisplay.Row {
        let value = trip.consumptionKWhPer100Km.map(perUnit)
        let usage = value.map(consumption) ?? String(appLocalized: "Unavailable")
        let detail = "\(distance(trip.distance, fraction: 1)) · \(usage)"
        let title = route(trip)
        let date = day(trip.startedAt)
        return TripsDisplay.Row(
            id: trip.id, title: title, date: date, detail: detail, consumption: value,
            accessibilityLabel: "\(title), \(date), \(detail)")
    }

    func detail(_ trip: Trip, cachedAt: Date?) -> TripDetailDisplay {
        let unavailable = String(appLocalized: "Unavailable")
        let consumption = trip.consumptionKWhPer100Km.map(perUnit).map(consumption)
        let energy = trip.energyKWh.map {
            Measurement(value: $0, unit: UnitEnergy.kilowattHours).formatted(
                .measurement(
                    width: .abbreviated, usage: .asProvided,
                    numberFormatStyle: .number.precision(.fractionLength(1))
                ).locale(locale))
        }
        let battery = battery(trip)
        let lines = [
            TripDetailDisplay.Line(
                id: "distance", title: String(appLocalized: "Distance"),
                value: distance(trip.distance, fraction: 1), symbol: "road.lanes", isAvailable: true
            ),
            TripDetailDisplay.Line(
                id: "duration", title: String(appLocalized: "Duration"),
                value: duration(trip.duration),
                symbol: "clock", isAvailable: true),
            TripDetailDisplay.Line(
                id: "energy", title: String(appLocalized: "Energy used"),
                value: energy ?? unavailable,
                symbol: "bolt", isAvailable: energy != nil),
            TripDetailDisplay.Line(
                id: "consumption", title: String(appLocalized: "Consumption"),
                value: consumption ?? unavailable, symbol: "gauge.with.dots.needle.33percent",
                isAvailable: consumption != nil),
            TripDetailDisplay.Line(
                id: "battery", title: String(appLocalized: "Battery"),
                value: battery ?? unavailable,
                symbol: "battery.75percent", isAvailable: battery != nil),
        ]
        return TripDetailDisplay(
            title: route(trip), date: interval(trip), lines: lines, footer: cachedAt.map(offline))
    }

    func offline(_ readAt: Date) -> String {
        String(appLocalized: "Offline. Showing trips from \(time(readAt))")
    }

    func route(_ trip: Trip) -> String {
        "\(trip.origin) → \(trip.destination)"
    }

    func perUnit(_ perHundredKilometers: Double) -> Double {
        usesMiles ? perHundredKilometers / milesPerKilometer : perHundredKilometers
    }

    func consumption(_ value: Double) -> String {
        let number = value.formatted(.number.precision(.fractionLength(1)).locale(locale))
        return usesMiles
            ? String(appLocalized: "\(number) kWh/100 mi")
            : String(appLocalized: "\(number) kWh/100 km")
    }

    func spokenConsumption(_ value: Double) -> String {
        let number = value.formatted(.number.precision(.fractionLength(1)).locale(locale))
        return usesMiles
            ? String(appLocalized: "\(number) kilowatt-hours per 100 miles")
            : String(appLocalized: "\(number) kilowatt-hours per 100 kilometers")
    }

    func distance(
        _ value: Measurement<UnitLength>, fraction: Int,
        width: Measurement<UnitLength>.FormatStyle.UnitWidth = .abbreviated
    ) -> String {
        value.formatted(
            .measurement(
                width: width, usage: .road,
                numberFormatStyle: .number.precision(.fractionLength(fraction))
            ).locale(locale))
    }

    func duration(_ value: Duration) -> String {
        var style = Duration.UnitsFormatStyle(
            allowedUnits: [.hours, .minutes], width: .abbreviated)
        style.locale = locale
        return value.formatted(style)
    }

    func battery(_ trip: Trip) -> String? {
        guard let start = trip.startPercent, let end = trip.endPercent else { return nil }
        let style = FloatingPointFormatStyle<Double>.Percent.percent.precision(.fractionLength(0))
            .locale(locale)
        return "\((Double(start) / 100).formatted(style)) → \((Double(end) / 100).formatted(style))"
    }

    func time(_ date: Date) -> String {
        var style = Date.FormatStyle(date: .omitted, time: .shortened, locale: locale)
        style.timeZone = calendar.timeZone
        return date.formatted(style)
    }

    func day(_ date: Date) -> String {
        if calendar.isDate(date, inSameDayAs: now) {
            return String(appLocalized: "Today, \(time(date))")
        }
        if let yesterday = calendar.date(byAdding: .day, value: -1, to: now),
            calendar.isDate(date, inSameDayAs: yesterday)
        {
            return String(appLocalized: "Yesterday, \(time(date))")
        }
        var style = Date.FormatStyle(locale: locale).month(.abbreviated).day().hour().minute()
        style.timeZone = calendar.timeZone
        return date.formatted(style)
    }

    func interval(_ trip: Trip) -> String {
        var style = Date.IntervalFormatStyle(date: .omitted, time: .shortened, locale: locale)
        style.timeZone = calendar.timeZone
        let hours = (trip.startedAt..<trip.endedAt).formatted(style)
        if calendar.isDate(trip.startedAt, inSameDayAs: now) {
            return String(appLocalized: "Today, \(hours)")
        }
        if let yesterday = calendar.date(byAdding: .day, value: -1, to: now),
            calendar.isDate(trip.startedAt, inSameDayAs: yesterday)
        {
            return String(appLocalized: "Yesterday, \(hours)")
        }
        var dayStyle = Date.FormatStyle(locale: locale).month(.abbreviated).day()
        dayStyle.timeZone = calendar.timeZone
        return "\(trip.startedAt.formatted(dayStyle)), \(hours)"
    }
}
