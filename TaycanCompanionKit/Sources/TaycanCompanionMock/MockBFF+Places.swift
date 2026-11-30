import Foundation
import TaycanCompanionDomain

extension MockBFF {
    func place(_ name: String, method: String, url: URL) -> (HTTPURLResponse, Data) {
        guard method == "GET" else { return reply(url, 405, ["error": "method_not_allowed"]) }
        guard let data = Self.fixtureData(name),
            var object = try? JSONSerialization.jsonObject(with: data) as? [String: Any]
        else { return reply(url, 404, ["error": "not_found"]) }
        object["read_at"] = ISO8601DateFormatter().string(from: now())
        return reply(url, 200, object)
    }

    func trips(_ id: String, _ url: URL) -> (HTTPURLResponse, Data)? {
        guard let data = Self.fixtureData("\(id)-trips"),
            var object = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
            let trips = object["trips"] as? [[String: Any]]
        else { return nil }
        let time = now()
        let formatter = ISO8601DateFormatter()
        object["read_at"] = formatter.string(from: time)
        object["trips"] = trips.compactMap { trip -> [String: Any]? in
            guard let (start, end) = dates(of: trip, before: time) else { return nil }
            var trip = trip
            trip["started_at"] = formatter.string(from: start)
            trip["ended_at"] = formatter.string(from: end)
            for key in ["days_ago", "start_time", "duration_minutes"] { trip[key] = nil }
            return trip
        }
        return reply(url, 200, object)
    }

    func dates(of trip: [String: Any], before time: Date) -> (Date, Date)? {
        guard let days = trip["days_ago"] as? Int, let clock = trip["start_time"] as? String,
            let minutes = trip["duration_minutes"] as? Int
        else { return nil }
        let parts = clock.split(separator: ":").compactMap { Int($0) }
        guard parts.count == 2,
            let day = calendar.date(
                byAdding: .day, value: -days, to: calendar.startOfDay(for: time)),
            var start = calendar.date(bySettingHour: parts[0], minute: parts[1], second: 0, of: day)
        else { return nil }
        let length = TimeInterval(minutes * 60)
        while start.addingTimeInterval(length) > time,
            let earlier = calendar.date(byAdding: .day, value: -1, to: start)
        {
            start = earlier
        }
        return (start, start.addingTimeInterval(length))
    }

    static func range(_ object: [String: Any], percent: Int) -> Int? {
        guard let range = object["estimated_range_km"] as? Double,
            let fixture = object["state_of_charge_percent"] as? Int, fixture > 0
        else { return nil }
        return Int((range * Double(percent) / Double(fixture)).rounded())
    }
}
