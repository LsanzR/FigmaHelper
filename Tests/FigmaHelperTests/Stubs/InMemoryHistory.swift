import FigmaHelperCore
import Foundation

actor InMemoryHistory: RequestHistoryRepository {
    private(set) var entries: [RequestEntry]
    var failsWrites = false

    init(entries: [RequestEntry] = []) {
        self.entries = entries
    }

    func setFailsWrites(_ value: Bool) {
        failsWrites = value
    }

    func add(_ entry: RequestEntry) async throws {
        try await add(contentsOf: [entry])
    }

    func add(contentsOf newEntries: [RequestEntry]) async throws {
        if failsWrites { throw PersistenceError.storeLoadFailed("stub") }
        entries.append(contentsOf: newEntries)
    }

    func requestDates(since date: Date) async throws -> [Date] {
        entries.map(\.date).filter { $0 >= date }.sorted()
    }

    func recentEntries(limit: Int) async throws -> [RequestEntry] {
        Array(entries.sorted { $0.date > $1.date }.prefix(limit))
    }

    func deleteEntries(before date: Date) async throws {
        entries.removeAll { $0.date < date }
    }

    func deleteAll() async throws {
        entries.removeAll()
    }
}
