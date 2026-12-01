import Foundation

/// Timestamps of requests sent to Figma, used to work out how much budget is left.
/// A value type with `now` and `calendar` injected, so every calculation is deterministic in tests.
public struct UsageLog: Equatable, Sendable {
    public private(set) var requests: [Date]

    public init(requests: [Date] = []) {
        self.requests = requests.sorted()
    }

    public mutating func record(at date: Date = .now) {
        requests.append(date)
        requests.sort()
    }

    public mutating func reset() {
        requests.removeAll()
    }

    public func snapshot(for limit: RateLimit, now: Date = .now, calendar: Calendar = .current) -> UsageSnapshot {
        let inWindow = requests(in: limit, now: now, calendar: calendar)
        return UsageSnapshot(
            limit: limit,
            used: inWindow.count,
            nextAvailable: nextAvailable(inWindow: inWindow, limit: limit, now: now, calendar: calendar),
            nextChange: nextChange(inWindow: inWindow, limit: limit, now: now, calendar: calendar)
        )
    }

    // MARK: - Window maths

    private func windowStart(for limit: RateLimit, now: Date, calendar: Calendar) -> Date {
        switch limit.window {
        case .minute: now.addingTimeInterval(-60)
        case .month: calendar.dateInterval(of: .month, for: now)?.start ?? now
        }
    }

    private func requests(in limit: RateLimit, now: Date, calendar: Calendar) -> [Date] {
        let start = windowStart(for: limit, now: now, calendar: calendar)
        return requests.filter { $0 > start && $0 <= now }
    }

    /// When the next request is allowed, or nil if one is allowed now.
    private func nextAvailable(inWindow: [Date], limit: RateLimit, now: Date, calendar: Calendar) -> Date? {
        guard inWindow.count >= limit.count else { return nil }
        switch limit.window {
        case .minute:
            // A slot frees up when the request that put us at the limit turns 60 seconds old.
            return inWindow[inWindow.count - limit.count].addingTimeInterval(60)
        case .month:
            return calendar.dateInterval(of: .month, for: now)?.end
        }
    }

    /// The next moment the used count drops, so the UI knows when to refresh.
    private func nextChange(inWindow: [Date], limit: RateLimit, now: Date, calendar: Calendar) -> Date? {
        guard let oldest = inWindow.first else { return nil }
        switch limit.window {
        case .minute: return oldest.addingTimeInterval(60)
        case .month: return calendar.dateInterval(of: .month, for: now)?.end
        }
    }
}

// Stored as a plain JSON array of dates, matching the format of earlier versions.
extension UsageLog: Codable {
    public init(from decoder: any Decoder) throws {
        let container = try decoder.singleValueContainer()
        self.init(requests: try container.decode([Date].self))
    }

    public func encode(to encoder: any Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encode(requests)
    }
}
