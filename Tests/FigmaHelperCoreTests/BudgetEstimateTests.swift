import Testing
@testable import FigmaHelperCore

@Suite("Budget estimate")
struct BudgetEstimateTests {
    private static let perMinute = RateLimit(count: 15, window: .minute)
    private static let perMonth = RateLimit(count: 20, window: .month)

    @Test("Estimates", arguments: [
        (0, perMinute, 15, BudgetEstimate.nothingPlanned),
        (10, perMinute, 15, .fitsNow(leftAfter: 5)),
        (15, perMinute, 15, .fitsNow(leftAfter: 0)),
        (40, perMinute, 15, .spreadOverMinutes(availableNow: 15, extraMinutes: 2)),
        (16, perMinute, 0, .spreadOverMinutes(availableNow: 0, extraMinutes: 2)),
        (5, perMonth, 12, .fitsNow(leftAfter: 7)),
        (25, perMonth, 20, .exceedsMonthlyBudget(overflow: 5, extraMonths: 1)),
        (61, perMonth, 0, .exceedsMonthlyBudget(overflow: 61, extraMonths: 4)),
    ])
    func estimate(planned: Int, limit: RateLimit, remaining: Int, expected: BudgetEstimate) {
        #expect(BudgetEstimate(planned: planned, limit: limit, remaining: remaining) == expected)
    }
}
