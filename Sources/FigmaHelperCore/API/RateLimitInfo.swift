import Foundation

/// Headers Figma sends with a 429 response.
public struct RateLimitInfo: Equatable, Sendable {
    /// Seconds to wait before retrying.
    public let retryAfter: Int?
    public let planTier: String?
    /// `low` for View/Collab seats, `high` for Dev/Full seats.
    public let limitType: String?
    public let upgradeLink: URL?

    public init(retryAfter: Int? = nil, planTier: String? = nil, limitType: String? = nil, upgradeLink: URL? = nil) {
        self.retryAfter = retryAfter
        self.planTier = planTier
        self.limitType = limitType
        self.upgradeLink = upgradeLink
    }

    /// The seat type Figma applied the limit for, if it told us.
    public var seat: Seat? {
        switch limitType?.lowercased() {
        case "low": .viewCollab
        case "high": .devFull
        default: nil
        }
    }

    /// For example "1d 3h" or "45s".
    public var retryAfterDescription: String? {
        retryAfter.map {
            Duration.seconds($0).formatted(.units(allowed: [.days, .hours, .minutes, .seconds], width: .narrow, maximumUnitCount: 2))
        }
    }
}
