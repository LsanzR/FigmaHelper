public enum UsageLevel: Equatable, Sendable {
    /// Less than 75% used.
    case available
    /// 75% or more used.
    case high
    /// Limit reached.
    case exhausted
}
