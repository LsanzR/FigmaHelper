import Foundation
import Testing
@testable import FigmaHelperCore

@Suite("Legacy usage.json import")
struct LegacyUsageImporterTests {
    private let directory = URL.temporaryDirectory.appending(path: "FigmaHelperTests-\(UUID().uuidString)")

    private var importer: LegacyUsageImporter {
        LegacyUsageImporter(fileURL: directory.appending(path: "usage.json"))
    }

    @Test func importsDatesAndArchivesTheFile() async throws {
        defer { try? FileManager.default.removeItem(at: directory) }
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        let dates = [Date(timeIntervalSince1970: 1_000), Date(timeIntervalSince1970: 2_000)]
        try JSONEncoder().encode(dates).write(to: importer.fileURL)
        let history = CoreDataRequestHistory(persistence: try PersistenceController(store: .inMemory))

        let count = try await importer.importIfNeeded(into: history)

        #expect(count == 2)
        #expect(try await history.requestDates(since: .distantPast) == dates)
        #expect(!FileManager.default.fileExists(atPath: importer.fileURL.path(percentEncoded: false)))
        #expect(FileManager.default.fileExists(atPath: importer.fileURL.appendingPathExtension("imported").path(percentEncoded: false)))

        // Running again is a no-op.
        #expect(try await importer.importIfNeeded(into: history) == 0)
    }

    @Test func missingFileImportsNothing() async throws {
        let history = CoreDataRequestHistory(persistence: try PersistenceController(store: .inMemory))
        #expect(try await importer.importIfNeeded(into: history) == 0)
    }
}
