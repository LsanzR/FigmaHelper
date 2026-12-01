/// What happens if you send `planned` requests with the budget left right now.
public enum BudgetEstimate: Equatable, Sendable {
    case nothingPlanned
    /// Everything fits in the current window.
    case fitsNow(leftAfter: Int)
    /// Per-minute limit: send `availableNow` immediately, the rest over `extraMinutes`.
    case spreadOverMinutes(availableNow: Int, extraMinutes: Int)
    /// Monthly limit: `overflow` requests won't fit until `extraMonths` more months.
    case exceedsMonthlyBudget(overflow: Int, extraMonths: Int)

    public init(planned: Int, limit: RateLimit, remaining: Int) {
        guard planned > 0 else {
            self = .nothingPlanned
            return
        }
        guard planned > remaining else {
            self = .fitsNow(leftAfter: remaining - planned)
            return
        }

        let overflow = planned - remaining
        let periods = (overflow + limit.count - 1) / limit.count // ceiling division

        self = switch limit.window {
        case .minute: .spreadOverMinutes(availableNow: remaining, extraMinutes: periods)
        case .month: .exceedsMonthlyBudget(overflow: overflow, extraMonths: periods)
        }
    }
}
