import Foundation
import TaycanCompanionDomain

public struct VehicleDisplay: Equatable, Sendable {
    public struct ChipItem: Identifiable, Equatable, Sendable {
        public enum Tone: Sendable { case neutral, info, success, warning }

        public let id: String
        public let title: String
        public let symbol: String
        public let tone: Tone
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
    public let range: String
    public let chips: [ChipItem]
    public let details: [Row]
    public let tires: [Row]
    public let accessibilityLabel: String
}

extension VehicleModel {
    public func display(at date: Date) -> VehicleDisplay? {
        guard let reading, let vehicle = selectedVehicle else { return nil }
        let status = reading.status
        let locale = locale()
        let percent = status.charge.fraction.formatted(
            .percent.precision(.fractionLength(0)).locale(locale))
        let range = Self.distance(status.estimatedRange, locale: locale)
        let freshness = freshnessText(at: date) ?? ""
        return VehicleDisplay(
            name: vehicle.displayName, percent: percent, fraction: status.charge.fraction,
            range: range, chips: Self.chips(for: status), details: details(status, locale: locale),
            tires: tires(status.tires, locale: locale),
            accessibilityLabel: String(
                appLocalized:
                    "\(vehicle.displayName). Battery, \(status.charge.percent) percent. Estimated range, \(Self.distance(status.estimatedRange, locale: locale, width: .wide)). \(freshness)."
            ))
    }

    public func chargingLine() -> String? {
        guard let status = reading?.status, status.plug == .charging,
            let endsAt = status.chargingEndsAt
        else { return nil }
        let time = endsAt.roundedUpToMinute().formatted(
            Date.FormatStyle(date: .omitted, time: .shortened, locale: locale()))
        return String(appLocalized: "Charging · full at \(time)")
    }

    public static let placeholder = VehicleDisplay(
        name: "Taycan 4S", percent: "00%", fraction: 0, range: "000 km", chips: [],
        details: [
            VehicleDisplay.Row(
                id: "odometer", title: String(appLocalized: "Odometer"), value: "00,000 km",
                symbol: "gauge.with.dots.needle.33percent",
                isAvailable: true),
            VehicleDisplay.Row(
                id: "cabin", title: String(appLocalized: "Cabin"), value: "00 °C",
                symbol: "thermometer.medium",
                isAvailable: true),
        ], tires: [], accessibilityLabel: "")

    static func chips(for status: VehicleStatus) -> [VehicleDisplay.ChipItem] {
        var chips: [VehicleDisplay.ChipItem] = [
            status.lock == .locked
                ? .init(
                    id: "lock", title: String(appLocalized: "Locked"), symbol: "lock",
                    tone: .neutral)
                : .init(
                    id: "lock", title: String(appLocalized: "Unlocked"), symbol: "lock.open",
                    tone: .neutral)
        ]
        switch status.plug {
        case .pluggedIn:
            chips.append(
                .init(
                    id: "plug", title: String(appLocalized: "Plugged in"), symbol: "powerplug",
                    tone: .info))
        case .charging:
            chips.append(
                .init(
                    id: "plug", title: String(appLocalized: "Charging"), symbol: "bolt",
                    tone: .success))
        case .unplugged:
            break
        }
        if status.charge.isLow {
            chips.append(
                .init(
                    id: "low", title: String(appLocalized: "Low battery"),
                    symbol: "battery.25percent", tone: .warning))
        }
        return chips
    }

    private func details(_ status: VehicleStatus, locale: Locale) -> [VehicleDisplay.Row] {
        let temperature = status.cabin.temperature.formatted(
            .measurement(
                width: .abbreviated, usage: .weather,
                numberFormatStyle: .number.precision(.fractionLength(0))
            ).locale(locale))
        return [
            VehicleDisplay.Row(
                id: "odometer", title: String(appLocalized: "Odometer"),
                value: Self.distance(status.odometer, locale: locale),
                symbol: "gauge.with.dots.needle.33percent", isAvailable: true),
            VehicleDisplay.Row(
                id: "cabin", title: String(appLocalized: "Cabin"), value: temperature,
                symbol: "thermometer.medium", isAvailable: true),
        ]
    }

    private func tires(_ tires: TirePressures, locale: Locale) -> [VehicleDisplay.Row] {
        TirePressures.Position.allCases.map { position in
            let value = tires[position]
            return VehicleDisplay.Row(
                id: position.rawValue, title: Self.title(for: position),
                value: value.map { Self.pressure($0, locale: locale) }
                    ?? String(appLocalized: "Unavailable"),
                symbol: "tirepressure", isAvailable: value != nil)
        }
    }

    static func title(for position: TirePressures.Position) -> String {
        switch position {
        case .frontLeft: String(appLocalized: "Front left")
        case .frontRight: String(appLocalized: "Front right")
        case .rearLeft: String(appLocalized: "Rear left")
        case .rearRight: String(appLocalized: "Rear right")
        }
    }

    static func distance(
        _ value: Measurement<UnitLength>, locale: Locale,
        width: Measurement<UnitLength>.FormatStyle.UnitWidth = .abbreviated
    ) -> String {
        value.formatted(
            .measurement(
                width: width, usage: .road, numberFormatStyle: .number.precision(.fractionLength(0))
            ).locale(locale))
    }

    static func pressure(_ value: Measurement<UnitPressure>, locale: Locale) -> String {
        let usesPSI = locale.measurementSystem == .us
        let converted =
            usesPSI ? value.converted(to: .poundsForcePerSquareInch) : value.converted(to: .bars)
        return converted.formatted(
            .measurement(
                width: .abbreviated, usage: .asProvided,
                numberFormatStyle: .number.precision(.fractionLength(usesPSI ? 0 : 1))
            ).locale(locale))
    }
}
