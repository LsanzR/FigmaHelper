import FigmaHelperCore
import Foundation
import Testing
@testable import FigmaHelper

@Suite("Budget store")
struct BudgetStoreTests {
    private let now = Date(timeIntervalSince1970: 1_800_000_000)

    private func makeStore(history: InMemoryHistory, preferences: InMemoryPreferences = InMemoryPreferences()) -> BudgetStore {
        let now = now
        return BudgetStore(history: history, preferences: preferences, now: { now })
    }

    @Test func loadPrunesOldHistoryAndCountsTheCurrentWindow() async {
        let old = RequestEntry(date: now.addingTimeInterval(-BudgetStore.retention - 1), link: nil, statusCode: 200)
        let recent = RequestEntry(date: now.addingTimeInterval(-10), link: nil, statusCode: 200)
        let history = InMemoryHistory(entries: [old, recent])
        let store = makeStore(history: history)

        await store.load()

        #expect(store.isLoaded)
        #expect(await history.entries == [recent])
        #expect(store.recentEntries == [recent])
        #expect(store.snapshot(at: now).used == 1)
    }

    @Test func recordCountsEvenWhenSavingFails() async {
        let history = InMemoryHistory()
        await history.setFailsWrites(true)
        let store = makeStore(history: history)
        await store.load()

        await store.record(RequestEntry(date: now, link: nil, statusCode: 200))

        #expect(store.snapshot(at: now).used == 1)
        #expect(store.errorMessage != nil)
    }

    @Test func resetClearsUsageAndHistory() async {
        let history = InMemoryHistory(entries: [RequestEntry(date: now, link: nil, statusCode: 200)])
        let store = makeStore(history: history)
        await store.load()

        await store.reset()

        #expect(store.snapshot(at: now).used == 0)
        #expect(store.recentEntries.isEmpty)
        #expect(await history.entries.isEmpty)
    }

    @Test func planAndSeatPersistToPreferences() async {
        let preferences = InMemoryPreferences(plan: .enterprise, seat: .devFull)
        let store = makeStore(history: InMemoryHistory(), preferences: preferences)
        #expect(store.limit == RateLimit(count: 20, window: .minute))

        store.plan = .organization
        #expect(preferences.plan == .organization)
        #expect(store.limit == RateLimit(count: 15, window: .minute))
    }
}
