import Foundation
import Testing
@testable import FigmaHelperCore

/// Each test gets its own in-memory store (sharing one NSManagedObjectModel), so the suite runs in parallel.
@Suite("Core Data request history")
struct CoreDataRequestHistoryTests {
    private let history: CoreDataRequestHistory
    private let base = Date(timeIntervalSince1970: 1_800_000_000)
    private let link = FigmaLink(fileKey: "KEY", nodeId: "454:2336", fileSlug: "My-App")

    init() throws {
        history = CoreDataRequestHistory(persistence: try PersistenceController(store: .inMemory))
    }

    @Test func roundTripsEveryField() async throws {
        let entry = RequestEntry(
            date: base, link: link, statusCode: 200,
            savedFile: URL(filePath: "/tmp/My-App_454-2336.json"), byteCount: 1_234
        )
        try await history.add(entry)

        let stored = try #require(try await history.recentEntries(limit: 10).first)
        #expect(stored == entry)
        #expect(stored.succeeded)
    }

    @Test func storesEntriesWithoutLinkOrStatus() async throws {
        let entry = RequestEntry(date: base, link: nil, statusCode: nil)
        try await history.add(entry)
        #expect(try await history.recentEntries(limit: 1) == [entry])
    }

    @Test func requestDatesFiltersAndSortsAscending() async throws {
        try await history.add(contentsOf: [
            RequestEntry(date: base.addingTimeInterval(30), link: link, statusCode: 200),
            RequestEntry(date: base.addingTimeInterval(-30), link: link, statusCode: 200),
            RequestEntry(date: base, link: link, statusCode: 404),
        ])
        let dates = try await history.requestDates(since: base)
        #expect(dates == [base, base.addingTimeInterval(30)])
    }

    @Test func recentEntriesAreNewestFirstAndLimited() async throws {
        let entries = (0..<5).map { RequestEntry(date: base.addingTimeInterval(Double($0)), link: link, statusCode: 200) }
        try await history.add(contentsOf: entries)
        let recent = try await history.recentEntries(limit: 3)
        #expect(recent.map(\.date) == [4, 3, 2].map { base.addingTimeInterval($0) })
    }

    @Test func deleteEntriesBeforeKeepsNewerOnes() async throws {
        try await history.add(contentsOf: [
            RequestEntry(date: base.addingTimeInterval(-1), link: link, statusCode: 200),
            RequestEntry(date: base, link: link, statusCode: 200),
        ])
        try await history.deleteEntries(before: base)
        #expect(try await history.requestDates(since: .distantPast) == [base])
    }

    @Test func deleteAllEmptiesTheStore() async throws {
        try await history.add(RequestEntry(date: base, link: link, statusCode: 200))
        try await history.deleteAll()
        #expect(try await history.recentEntries(limit: 10).isEmpty)
    }

    @Test func reinsertingTheSameIdUpdatesInsteadOfDuplicating() async throws {
        let id = UUID()
        try await history.add(RequestEntry(id: id, date: base, link: link, statusCode: 500))
        try await history.add(RequestEntry(id: id, date: base, link: link, statusCode: 200))
        let all = try await history.recentEntries(limit: 10)
        #expect(all.count == 1)
        #expect(all.first?.statusCode == 200)
    }

    @Test func persistsAcrossControllersOnDisk() async throws {
        let directory = URL.temporaryDirectory.appending(path: "FigmaHelperTests-\(UUID().uuidString)")
        defer { try? FileManager.default.removeItem(at: directory) }
        let url = directory.appending(path: "History.sqlite")

        try await CoreDataRequestHistory(persistence: try PersistenceController(store: .sqlite(url)))
            .add(RequestEntry(date: base, link: link, statusCode: 200))
        let reopened = CoreDataRequestHistory(persistence: try PersistenceController(store: .sqlite(url)))
        #expect(try await reopened.requestDates(since: .distantPast) == [base])
    }
}
