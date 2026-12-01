import Foundation

/// One-time move of the old ~/Library/Application Support/FigmaHelper/usage.json (a JSON array of
/// request dates) into the Core Data history. The file is renamed rather than deleted.
public struct LegacyUsageImporter: Sendable {
    public let fileURL: URL

    public init(fileURL: URL = URL.applicationSupportDirectory.appending(path: "FigmaHelper/usage.json")) {
        self.fileURL = fileURL
    }

    /// Returns how many entries were imported; 0 if there was nothing to import.
    @discardableResult
    public func importIfNeeded(into history: some RequestHistoryRepository) async throws -> Int {
        let fileManager = FileManager.default
        guard fileManager.fileExists(atPath: fileURL.path(percentEncoded: false)) else { return 0 }

        let dates = (try? JSONDecoder().decode([Date].self, from: Data(contentsOf: fileURL))) ?? []
        try await history.add(contentsOf: dates.map { RequestEntry(date: $0, link: nil, statusCode: nil) })

        let archived = fileURL.appendingPathExtension("imported")
        try? fileManager.removeItem(at: archived)
        try fileManager.moveItem(at: fileURL, to: archived)
        return dates.count
    }
}
