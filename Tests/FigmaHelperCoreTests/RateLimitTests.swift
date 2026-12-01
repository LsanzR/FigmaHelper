import Testing
@testable import FigmaHelperCore

@Suite("Tier 1 rate limits")
struct RateLimitTests {
    @Test("View/Collab seats get 20 requests a month on every plan", arguments: Plan.allCases)
    func viewCollab(plan: Plan) {
        #expect(RateLimit.tier1(plan: plan, seat: .viewCollab) == RateLimit(count: 20, window: .month))
    }

    @Test("Dev/Full seats", arguments: [
        (Plan.starter, RateLimit(count: 20, window: .month)),
        (.professional, RateLimit(count: 10, window: .minute)),
        (.organization, RateLimit(count: 15, window: .minute)),
        (.enterprise, RateLimit(count: 20, window: .minute)),
    ])
    func devFull(plan: Plan, expected: RateLimit) {
        #expect(RateLimit.tier1(plan: plan, seat: .devFull) == expected)
    }
}
