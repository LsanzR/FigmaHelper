import Foundation
import Testing
@testable import FigmaHelperCore

@Suite("Usage log budget maths")
struct UsageLogTests {
    /// Fixed UTC calendar so month boundaries don't depend on the machine's time zone.
    private let calendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = .gmt
        return calendar
    }()

    private func date(_ string: String) throws -> Date {
        try Date(string, strategy: .iso8601)
    }

    // MARK: Per-minute window

    @Test func minuteWindowCountsOnlyTheLast60Seconds() throws {
        let now = try date("2026-12-01T12:00:00Z")
        let log = UsageLog(requests: [
            now.addingTimeInterval(-61), // outside
            now.addingTimeInterval(-60), // exactly 60s old: outside
            now.addingTimeInterval(-59),
            now.addingTimeInterval(-1),
        ])
        let snapshot = log.snapshot(for: RateLimit(count: 10, window: .minute), now: now, calendar: calendar)
        #expect(snapshot.used == 2)
        #expect(snapshot.remaining == 8)
        #expect(snapshot.nextAvailable == nil)
        #expect(snapshot.nextChange == now.addingTimeInterval(1))
    }

    @Test func minuteWindowNextSlotFreesWhenOldestCountedRequestExpires() throws {
        let now = try date("2026-12-01T12:00:00Z")
        let limit = RateLimit(count: 2, window: .minute)
        let log = UsageLog(requests: [now.addingTimeInterval(-50), now.addingTimeInterval(-10)])

        let snapshot = log.snapshot(for: limit, now: now, calendar: calendar)
        #expect(snapshot.level == .exhausted)
        let next = try #require(snapshot.nextAvailable)
        #expect(next == now.addingTimeInterval(10))

        // Once that moment arrives, one request is available again.
        #expect(log.snapshot(for: limit, now: next, calendar: calendar).remaining == 1)
    }

    // MARK: Monthly window

    @Test func monthWindowUsesTheCalendarMonth() throws {
        let now = try date("2026-12-15T09:00:00Z")
        let log = UsageLog(requests: [
            try date("2026-11-30T23:59:59Z"), // previous month
            try date("2026-12-01T00:00:01Z"),
            try date("2026-12-10T10:00:00Z"),
        ])
        let snapshot = log.snapshot(for: RateLimit(count: 20, window: .month), now: now, calendar: calendar)
        #expect(snapshot.used == 2)
        #expect(snapshot.nextChange == (try date("2027-01-01T00:00:00Z")))
    }

    @Test func exhaustedMonthResetsAtStartOfNextMonth() throws {
        let now = try date("2026-12-15T09:00:00Z")
        let requests = (0..<3).map { now.addingTimeInterval(TimeInterval(-$0 * 3600)) }
        let snapshot = UsageLog(requests: requests)
            .snapshot(for: RateLimit(count: 3, window: .month), now: now, calendar: calendar)
        #expect(snapshot.remaining == 0)
        #expect(snapshot.nextAvailable == (try date("2027-01-01T00:00:00Z")))
    }

    @Test func futureTimestampsAreIgnored() throws {
        let now = try date("2026-12-01T12:00:00Z")
        let log = UsageLog(requests: [now.addingTimeInterval(30)])
        #expect(log.snapshot(for: RateLimit(count: 10, window: .minute), now: now, calendar: calendar).used == 0)
    }

    // MARK: Levels

    @Test("Usage level thresholds", arguments: [
        (0, UsageLevel.available), (14, .available), (15, .high), (19, .high), (20, .exhausted), (25, .exhausted),
    ])
    func level(used: Int, expected: UsageLevel) {
        let snapshot = UsageSnapshot(limit: RateLimit(count: 20, window: .month), used: used, nextAvailable: nil, nextChange: nil)
        #expect(snapshot.level == expected)
    }

    // MARK: Mutation

    @Test func recordKeepsRequestsSortedAndResetClears() throws {
        let now = try date("2026-12-01T12:00:00Z")
        var log = UsageLog()
        log.record(at: now)
        log.record(at: now.addingTimeInterval(-5))
        #expect(log.requests == [now.addingTimeInterval(-5), now])
        log.reset()
        #expect(log.requests.isEmpty)
    }
}
