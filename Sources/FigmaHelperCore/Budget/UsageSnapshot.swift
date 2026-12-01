import Foundation

/// Budget usage at one moment in time, for one rate limit.
public struct UsageSnapshot: Equatable, Sendable {
    public let limit: RateLimit
    public let used: Int
    /// When the next request is allowed, or nil if one is allowed now.
    public let nextAvailable: Date?
    /// The next moment `used` will drop.
    public let nextChange: Date?

    public init(limit: RateLimit, used: Int, nextAvailable: Date?, nextChange: Date?) {
        self.limit = limit
        self.used = used
        self.nextAvailable = nextAvailable
        self.nextChange = nextChange
    }

    public var remaining: Int { max(0, limit.count - used) }

    public var level: UsageLevel {
        if used >= limit.count {
            .exhausted
        } else if used * 4 >= limit.count * 3 {
            .high
        } else {
            .available
        }
    }
}
