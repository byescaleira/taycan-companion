import Foundation
import TaycanCompanionDomain

public struct ChargingDisplay: Equatable, Sendable {
    public enum Action: Equatable, Sendable {
        case start(isEnabled: Bool)
        case stop(isEnabled: Bool)
    }

    public struct Row: Identifiable, Equatable, Sendable {
        public let id: String
        public let title: String
        public let value: String
        public let symbol: String
        public let isAvailable: Bool
    }

    public let name: String
    public let percent: String
    public let fraction: Double
    public let limit: String
    public let status: String
    public let headline: String
    public let result: String?
    public let rows: [Row]
    public let action: Action
    public let accessibilityLabel: String
}

extension ChargingModel {
    public var isUnplugged: Bool {
        guard let session = reading?.session else { return false }
        return !session.isPlugged && session.phase != .interrupted
    }

    public func estimate() -> ChargingEstimate? {
        guard let reading, let vehicle = selectedVehicle else { return nil }
        let session = reading.session
        return ChargingEstimate.make(
            percent: session.charge.percent, limit: reading.settings.limit,
            charger: session.charger, departure: reading.settings.activeDeparture,
            spec: vehicle.spec, now: now(), calendar: calendar, speed: speed())
    }

    public func display() -> ChargingDisplay? {
        guard let reading, let vehicle = selectedVehicle else { return nil }
        let session = reading.session
        let locale = locale()
        let percent = session.charge.fraction.formatted(
            .percent.precision(.fractionLength(0)).locale(locale))
        let limit = String(appLocalized: "Limit \(session.limit.percent)%")
        let headline = headline(for: session)
        let canChange = !isOffline && !isSending
        let action: ChargingDisplay.Action =
            session.phase == .charging
            ? .stop(isEnabled: canChange) : .start(isEnabled: canChange && session.canStart)
        return ChargingDisplay(
            name: vehicle.displayName, percent: percent, fraction: session.charge.fraction,
            limit: limit, status: status(for: session), headline: headline,
            result: result(for: session), rows: rows(for: session), action: action,
            accessibilityLabel: accessibility(vehicle: vehicle, session: session))
    }

    public var unpluggedText: String {
        let name = selectedVehicle?.displayName ?? ""
        let percent = reading?.session.charge.percent ?? 0
        return String(
            appLocalized:
                "The \(name) is at \(percent)%. Plug it in, or choose a charger in Settings › Demo."
        )
    }

    public var footer: String? {
        if isOffline {
            return String(appLocalized: "You're offline. Charging can't be changed right now.")
        }
        if let commandError { return commandMessage(commandError) }
        if refreshError != nil {
            return String(appLocalized: "Couldn't refresh. Showing the last reading.")
        }
        if let session = reading?.session, session.phase != .charging, session.isPlugged,
            session.isAtLimit
        {
            return TaycanCompanionError.atLimit(session.limit.percent).errorDescription
        }
        return nil
    }

    public var activitiesNotice: String? {
        activitiesEnabled
            ? nil
            : String(
                appLocalized:
                    "Live Activities are off. Turn them on in Settings › Taycan Companion Concept to follow the charge from the Lock Screen."
            )
    }

    func commandMessage(_ error: TaycanCompanionError) -> String {
        switch error {
        case .timeout, .notPluggedIn, .atLimit, .invalidLimit:
            return error.errorDescription ?? ""
        default:
            return reading?.session.phase == .charging
                ? String(appLocalized: "Couldn't stop charging. Try again.")
                : String(appLocalized: "Couldn't start charging. Try again.")
        }
    }

    func headline(for session: ChargingSession) -> String {
        let estimate = estimate()
        switch session.phase {
        case .charging:
            guard let endsAt = session.endsAt ?? estimate?.endsAt else {
                return String(appLocalized: "Unavailable")
            }
            let remaining = Duration.seconds(max(endsAt.timeIntervalSince(now()), 0))
            return String(
                appLocalized:
                    "Full in \(Self.duration(remaining, locale: locale())) · \(time(endsAt, roundingUp: true))"
            )
        case .completed:
            let at = session.endsAt.map { time($0, roundingUp: true) } ?? ""
            return String(appLocalized: "Charged to \(session.charge.percent)% at \(at)")
        case .interrupted:
            return String(appLocalized: "Charging stopped. The car was unplugged.")
        case .scheduled, .idle:
            if session.isAtLimit {
                return String(appLocalized: "Already at the \(session.limit.percent)% limit.")
            }
            guard let estimate else { return String(appLocalized: "Unavailable") }
            if session.phase == .scheduled, let startsAt = estimate.startsAt,
                let departure = estimate.departure
            {
                return String(
                    appLocalized: "Starts at \(time(startsAt)) · Ready by \(time(departure))")
            }
            return String(
                appLocalized:
                    "Charges to \(session.limit.percent)% in \(Self.duration(estimate.timeToLimit, locale: locale()))"
            )
        }
    }

    func status(for session: ChargingSession) -> String {
        let charger = Self.chargerTitle(session.charger)
        switch session.phase {
        case .charging: return String(appLocalized: "Charging · \(charger)")
        case .scheduled: return String(appLocalized: "Scheduled · \(charger)")
        case .idle, .completed, .interrupted:
            return session.isPlugged
                ? String(appLocalized: "Plugged in · \(charger)")
                : String(appLocalized: "Unplugged")
        }
    }

    func result(for session: ChargingSession) -> String? {
        guard session.phase == .completed, let started = session.startedAt,
            let ended = session.endsAt
        else { return nil }
        let energy = session.energyAddedKWh.map { Self.energy($0, locale: locale()) }
        let span = Self.duration(.seconds(ended.timeIntervalSince(started)), locale: locale())
        guard let energy else { return String(appLocalized: "Charged in \(span)") }
        return String(appLocalized: "\(energy) added in \(span)")
    }

    func rows(for session: ChargingSession) -> [ChargingDisplay.Row] {
        let locale = locale()
        let unavailable = String(appLocalized: "Unavailable")
        var rows: [ChargingDisplay.Row] = []
        if session.phase == .charging {
            rows.append(
                .init(
                    id: "power", title: String(appLocalized: "Power"),
                    value: session.powerKW.map { Self.power($0, locale: locale) } ?? unavailable,
                    symbol: "bolt", isAvailable: session.powerKW != nil))
        }
        if [.charging, .completed, .interrupted].contains(session.phase) {
            rows.append(
                .init(
                    id: "energy", title: String(appLocalized: "Energy added"),
                    value: session.energyAddedKWh.map { Self.energy($0, locale: locale) }
                        ?? unavailable,
                    symbol: "battery.100percent.bolt", isAvailable: session.energyAddedKWh != nil))
        }
        rows.append(
            .init(
                id: "charger", title: String(appLocalized: "Charger"),
                value: Self.chargerTitle(session.charger), symbol: "powerplug",
                isAvailable: session.charger != nil))
        return rows
    }

    func accessibility(vehicle: Vehicle, session: ChargingSession) -> String {
        let percent = session.charge.percent
        let limit = session.limit.percent
        switch session.phase {
        case .charging:
            let endsAt = session.endsAt ?? now()
            let remaining = Self.duration(
                .seconds(max(endsAt.timeIntervalSince(now()), 0)), locale: locale(), width: .wide)
            return String(
                appLocalized:
                    "\(vehicle.displayName). Charging, \(percent) percent. Limit \(limit) percent. Full in \(remaining), at \(time(endsAt, roundingUp: true))."
            )
        default:
            return String(
                appLocalized:
                    "\(vehicle.displayName). \(status(for: session)), \(percent) percent. Limit \(limit) percent. \(headline(for: session))"
            )
        }
    }

    func time(_ date: Date, roundingUp: Bool = false) -> String {
        let date = roundingUp ? date.roundedUpToMinute(calendar: calendar) : date
        var style = Date.FormatStyle(date: .omitted, time: .shortened, locale: locale())
        style.timeZone = calendar.timeZone
        return date.formatted(style)
    }

    static func duration(
        _ duration: Duration, locale: Locale,
        width: Duration.UnitsFormatStyle.UnitWidth = .abbreviated
    ) -> String {
        let minutes = (duration.seconds / 60).rounded(.up)
        guard duration.seconds >= 60 else { return String(appLocalized: "Less than a minute") }
        var style = Duration.UnitsFormatStyle(allowedUnits: [.hours, .minutes], width: width)
        style.locale = locale
        return Duration.seconds(minutes * 60).formatted(style)
    }

    static func power(_ kilowatts: Double, locale: Locale) -> String {
        Measurement(value: kilowatts, unit: UnitPower.kilowatts).formatted(
            .measurement(
                width: .abbreviated, usage: .asProvided,
                numberFormatStyle: .number.precision(.fractionLength(0))
            ).locale(locale))
    }

    static func energy(_ kilowattHours: Double, locale: Locale) -> String {
        Measurement(value: kilowattHours, unit: UnitEnergy.kilowattHours).formatted(
            .measurement(
                width: .abbreviated, usage: .asProvided,
                numberFormatStyle: .number.precision(.fractionLength(1))
            ).locale(locale))
    }

    public static func chargerTitle(_ charger: ChargerKind?) -> String {
        switch charger {
        case .homeAC: String(appLocalized: "Home (11 kW)")
        case .fastDC: String(appLocalized: "Fast charger")
        case .unplugged: String(appLocalized: "Unplugged")
        case nil: String(appLocalized: "Unavailable")
        }
    }
}
