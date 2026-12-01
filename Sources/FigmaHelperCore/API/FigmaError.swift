public enum FigmaError: Error, Equatable, Sendable {
    case invalidRequest
    case invalidResponse
    case http(status: Int, message: String)
    case rateLimited(RateLimitInfo)
    case invalidJSON

    /// Whether the request reached Figma and so used up part of the rate-limit budget.
    /// A 429 is the limiter itself refusing the call, so it doesn't count.
    public var countsAgainstBudget: Bool {
        switch self {
        case .http, .invalidJSON: true
        case .invalidRequest, .invalidResponse, .rateLimited: false
        }
    }

    /// The HTTP status to record in the history, when the request reached Figma.
    public var statusCode: Int? {
        switch self {
        case .http(let status, _): status
        case .rateLimited: 429
        case .invalidJSON: 200
        case .invalidRequest, .invalidResponse: nil
        }
    }
}
