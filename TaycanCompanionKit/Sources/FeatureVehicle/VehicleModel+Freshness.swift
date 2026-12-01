import Foundation
import TaycanCompanionDomain

public enum ReadingFreshness: Equatable, Sendable {
    case current, stale, offline
}

extension VehicleModel {
    static let staleAfter: TimeInterval = 15 * 60

    public func freshness(at date: Date) -> ReadingFreshness? {
        guard let reading else { return nil }
        if reading.isFromCache { return .offline }
        return date.timeIntervalSince(reading.status.readAt) > Self.staleAfter ? .stale : .current
    }

    public func freshnessText(at date: Date) -> String? {
        guard let reading, let freshness = freshness(at: date) else { return nil }
        let readAt = reading.status.readAt
        let minutes = max(Int(date.timeIntervalSince(readAt) / 60), 0)
        switch freshness {
        case .offline:
            let time = readAt.formatted(
                Date.FormatStyle(date: .omitted, time: .shortened, locale: locale()))
            return String(appLocalized: "Offline. Showing the reading from \(time)")
        case .current:
            return minutes == 0
                ? String(appLocalized: "Updated just now")
                : String(appLocalized: "Updated \(minutes) min ago")
        case .stale:
            if minutes < 60 { return String(appLocalized: "Last reading \(minutes) min ago") }
            if minutes < 24 * 60 {
                return String(appLocalized: "Last reading \(minutes / 60) h ago")
            }
            return String(appLocalized: "Last reading \(minutes / (24 * 60)) d ago")
        }
    }

    public func showsRefreshInHero(at date: Date) -> Bool {
        freshness(at: date) == .stale
    }

    public var refreshFooter: String? {
        refreshError == nil
            ? nil : String(appLocalized: "Couldn't refresh. Showing the last reading.")
    }

    public var heroFooter: String {
        let range = String(appLocalized: "Range is the car's estimate.")
        guard let refreshFooter else { return range }
        return "\(refreshFooter) \(range)"
    }
}
