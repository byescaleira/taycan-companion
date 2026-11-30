import Foundation

public enum ChargingCurve {
    static let stepPercent = 0.1
    static let acTaperStart = 90.0
    static let acFloorKW = 3.0
    static let dcTaperStart = 50.0
    static let dcKnee = 80.0
    static let dcKneeShare = 0.3
    static let dcEndShare = 0.1

    public static func power(
        percent: Double, charger: ChargerKind, spec: VehicleSpec, capKW: Double? = nil
    ) -> Double {
        let power = curvePower(percent: percent, charger: charger, spec: spec)
        guard let capKW else { return power }
        return min(power, max(capKW, 0))
    }

    private static func curvePower(percent: Double, charger: ChargerKind, spec: VehicleSpec)
        -> Double
    {
        let percent = min(max(percent, 0), 100)
        switch charger {
        case .unplugged:
            return 0
        case .homeAC:
            let maximum = spec.maxACChargingKW
            guard percent > acTaperStart else { return maximum }
            return interpolate(maximum, acFloorKW, (percent - acTaperStart) / (100 - acTaperStart))
        case .fastDC:
            let maximum = spec.maxDCChargingKW
            if percent <= dcTaperStart { return maximum }
            if percent <= dcKnee {
                return interpolate(
                    maximum, maximum * dcKneeShare,
                    (percent - dcTaperStart) / (dcKnee - dcTaperStart))
            }
            return interpolate(
                maximum * dcKneeShare, maximum * dcEndShare, (percent - dcKnee) / (100 - dcKnee))
        }
    }

    public static func duration(
        from start: Double, to end: Double, charger: ChargerKind, spec: VehicleSpec,
        speed: ChargingSpeed = .realTime, capKW: Double? = nil
    ) -> Duration? {
        guard charger.isPlugged else { return nil }
        guard end > start else { return .zero }
        var hours = 0.0
        var percent = start
        while percent < end {
            let step = min(stepPercent, end - percent)
            let power = self.power(
                percent: percent + step / 2, charger: charger, spec: spec, capKW: capKW)
            guard power > 0 else { return nil }
            hours += spec.usableBatteryKWh * step / 100 / power
            percent += step
        }
        return .seconds(hours * 3600 / speed.factor)
    }

    public static func percent(
        after elapsed: Duration, from start: Double, limit: ChargeLimit, charger: ChargerKind,
        spec: VehicleSpec, speed: ChargingSpeed = .realTime
    ) -> Double {
        let end = Double(limit.percent)
        guard charger.isPlugged, start < end else { return start }
        var remaining = elapsed.seconds * speed.factor / 3600
        var percent = start
        while percent < end, remaining > 0 {
            let step = min(stepPercent, end - percent)
            let power = self.power(percent: percent + step / 2, charger: charger, spec: spec)
            guard power > 0 else { break }
            let hours = spec.usableBatteryKWh * step / 100 / power
            if hours >= remaining {
                percent += step * remaining / hours
                remaining = 0
            } else {
                percent += step
                remaining -= hours
            }
        }
        return min(percent, end)
    }

    public static func energy(from start: Double, to end: Double, spec: VehicleSpec) -> Double {
        max(end - start, 0) * spec.usableBatteryKWh / 100
    }

    private static func interpolate(_ from: Double, _ to: Double, _ fraction: Double) -> Double {
        from + (to - from) * min(max(fraction, 0), 1)
    }
}

extension Duration {
    public var seconds: Double {
        let parts = components
        return Double(parts.seconds) + Double(parts.attoseconds) / 1e18
    }
}
