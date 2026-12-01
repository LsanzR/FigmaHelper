import Foundation

/// Boundary for the local history of Figma requests (drives the rate-limit budget and recent downloads).
public protocol RequestHistoryRepository: Sendable {
    func add(_ entry: RequestEntry) async throws
    /// Bulk insert, used for the one-time import of the legacy usage.json.
    func add(contentsOf entries: [RequestEntry]) async throws
    /// Timestamps of every request on or after `date`, oldest first.
    func requestDates(since date: Date) async throws -> [Date]
    /// Newest first.
    func recentEntries(limit: Int) async throws -> [RequestEntry]
    func deleteEntries(before date: Date) async throws
    func deleteAll() async throws
}
