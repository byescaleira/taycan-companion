import Foundation
import TaycanCompanionDomain

extension MockBFF {
    func charging(
        _ id: VehicleID, action: String?, method: String, body: Data?, url: URL
    ) async -> (HTTPURLResponse, Data) {
        let time = now()
        do {
            let result: (ChargingSession, ChargingSettings)
            switch (method, action) {
            case ("GET", nil):
                result = try await charging.session(for: id, at: time)
            case ("POST", "start"):
                result = try await charging.start(id, at: time)
            case ("POST", "stop"):
                result = try await charging.stop(id, at: time)
            case ("PUT", "settings"):
                guard let settings = Self.settings(from: body) else {
                    return reply(url, 422, ["error": "invalid_limit"])
                }
                result = try await charging.save(
                    limitPercent: settings.limit, departure: settings.departure, for: id, at: time)
            case (_, nil), (_, "start"), (_, "stop"), (_, "settings"):
                return reply(url, 405, ["error": "method_not_allowed"])
            default:
                return reply(url, 404, ["error": "not_found"])
            }
            return reply(url, 200, Self.object(result.0, result.1))
        } catch TaycanCompanionError.notPluggedIn {
            return reply(url, 409, ["error": "not_plugged_in"])
        } catch TaycanCompanionError.atLimit(let limit) {
            return reply(url, 409, ["error": "at_limit", "limit_percent": limit])
        } catch TaycanCompanionError.invalidLimit {
            return reply(url, 422, ["error": "invalid_limit"])
        } catch {
            return reply(url, 404, ["error": "unknown_vehicle"])
        }
    }

    static func settings(from body: Data?) -> (limit: Int, departure: DepartureSchedule?)? {
        guard let body,
            let object = try? JSONSerialization.jsonObject(with: body) as? [String: Any],
            let limit = object["limit_percent"] as? Int
        else { return nil }
        guard let departure = object["departure"] as? [String: Any],
            let hour = departure["hour"] as? Int, let minute = departure["minute"] as? Int
        else { return (limit, nil) }
        let enabled = departure["enabled"] as? Bool ?? true
        return (limit, DepartureSchedule(hour: hour, minute: minute, isEnabled: enabled))
    }

    static func object(_ session: ChargingSession, _ settings: ChargingSettings) -> [String: Any] {
        let format = ISO8601DateFormatter()
        var object: [String: Any] = [
            "vehicle_id": session.vehicleID.rawValue,
            "phase": session.phase.rawValue,
            "state_of_charge_percent": session.charge.percent,
            "limit_percent": session.limit.percent,
            "read_at": format.string(from: session.readAt),
        ]
        if let charger = session.charger { object["charger"] = wire(charger) }
        if let power = session.powerKW { object["power_kw"] = (power * 10).rounded() / 10 }
        if let energy = session.energyAddedKWh {
            object["energy_added_kwh"] = (energy * 100).rounded() / 100
        }
        if let startedAt = session.startedAt {
            object["started_at"] = format.string(from: startedAt)
        }
        if let endsAt = session.endsAt { object["ends_at"] = format.string(from: endsAt) }
        if let departure = settings.departure {
            object["departure"] = [
                "hour": departure.hour, "minute": departure.minute, "enabled": departure.isEnabled,
            ]
        }
        return object
    }

    static func wire(_ charger: ChargerKind) -> String {
        switch charger {
        case .unplugged: "unplugged"
        case .homeAC: "home_ac"
        case .fastDC: "fast_dc"
        }
    }
}
