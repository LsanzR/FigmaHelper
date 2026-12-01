import FigmaHelperCore
import Foundation
import Observation

/// Shared rate-limit state: plan and seat, the requests counted in the current window, and recent
/// history. Backed by the Core Data history through `RequestHistoryRepository`.
@Observable
final class BudgetStore {
    static let recentLimit = 8
    /// History older than this is pruned at launch; the budget only needs the current month.
    static let retention: TimeInterval = 90 * 24 * 60 * 60

    var plan: Plan {
        didSet { preferences.plan = plan }
    }
    var seat: Seat {
        didSet { preferences.seat = seat }
    }

    private(set) var usage = UsageLog()
    private(set) var recentEntries: [RequestEntry] = []
    private(set) var blockedUntil: Date?
    private(set) var isLoaded = false
    private(set) var errorMessage: String?

    @ObservationIgnored private let history: any RequestHistoryRepository
    @ObservationIgnored private let legacyImporter: LegacyUsageImporter?
    @ObservationIgnored private let preferences: any PreferencesStoring
    @ObservationIgnored private let calendar: Calendar
    @ObservationIgnored private let now: () -> Date

    init(
        history: any RequestHistoryRepository,
        preferences: any PreferencesStoring,
        legacyImporter: LegacyUsageImporter? = nil,
        startupError: String? = nil,
        calendar: Calendar = .current,
        now: @escaping () -> Date = { .now }
    ) {
        self.history = history
        self.preferences = preferences
        self.legacyImporter = legacyImporter
        self.calendar = calendar
        self.now = now
        plan = preferences.plan ?? .professional
        seat = preferences.seat ?? .viewCollab
        errorMessage = startupError
    }

    var limit: RateLimit { .tier1(plan: plan, seat: seat) }

    func snapshot(at date: Date) -> UsageSnapshot {
        usage.snapshot(for: limit, now: date, calendar: calendar)
    }

    // MARK: - Intents

    /// Imports the legacy usage.json once, prunes old history and loads the current window.
    func load() async {
        guard !isLoaded else { return }
        do {
            if let legacyImporter {
                try await legacyImporter.importIfNeeded(into: history)
            }
            try await history.deleteEntries(before: now().addingTimeInterval(-Self.retention))
            usage = UsageLog(requests: try await history.requestDates(since: windowStart))
            recentEntries = try await history.recentEntries(limit: Self.recentLimit)
        } catch {
            errorMessage = userMessage(for: error)
        }
        // Even after a failure, allow downloads: usage is then counted in memory for this session.
        isLoaded = true
    }

    /// Counts the request immediately, then persists it.
    func record(_ entry: RequestEntry) async {
        usage.record(at: entry.date)
        recentEntries.insert(entry, at: 0)
        recentEntries = Array(recentEntries.prefix(Self.recentLimit))
        do {
            try await history.add(entry)
        } catch {
            errorMessage = userMessage(for: error)
        }
    }

    func reset() async {
        do {
            try await history.deleteAll()
            usage.reset()
            recentEntries = []
            errorMessage = nil
        } catch {
            errorMessage = userMessage(for: error)
        }
    }

    func block(until date: Date) {
        blockedUntil = date
    }

    /// Earliest date any window needs: the start of the month, or 60 s ago if that's earlier.
    private var windowStart: Date {
        let current = now()
        let monthStart = calendar.dateInterval(of: .month, for: current)?.start ?? current
        return min(monthStart, current.addingTimeInterval(-60))
    }
}
