/// A request allowance for one time window.
public struct RateLimit: Equatable, Sendable {
    public enum Window: Equatable, Sendable {
        /// Sliding 60-second window.
        case minute
        /// Calendar month.
        case month
    }

    public let count: Int
    public let window: Window

    public init(count: Int, window: Window) {
        precondition(count > 0, "A rate limit must allow at least one request")
        self.count = count
        self.window = window
    }

    /// Tier 1 endpoints (GET file, GET file nodes, GET image). Edit here if Figma changes its pricing.
    ///
    ///                 Starter     Professional   Organization   Enterprise
    ///   View, Collab  20/month    20/month       20/month       20/month
    ///   Dev, Full     n/a         10/min         15/min         20/min
    ///
    /// Starter has no Dev/Full seats, so it falls back to the View/Collab allowance.
    public static func tier1(plan: Plan, seat: Seat) -> RateLimit {
        switch (seat, plan) {
        case (.viewCollab, _), (.devFull, .starter):
            RateLimit(count: 20, window: .month)
        case (.devFull, .professional):
            RateLimit(count: 10, window: .minute)
        case (.devFull, .organization):
            RateLimit(count: 15, window: .minute)
        case (.devFull, .enterprise):
            RateLimit(count: 20, window: .minute)
        }
    }
}
