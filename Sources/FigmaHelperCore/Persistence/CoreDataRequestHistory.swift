import CoreData

/// Core Data implementation of the request history. Every operation runs on its own background
/// context and returns Sendable values only.
public struct CoreDataRequestHistory: RequestHistoryRepository {
    private let persistence: PersistenceController

    public init(persistence: PersistenceController) {
        self.persistence = persistence
    }

    public func add(_ entry: RequestEntry) async throws {
        try await add(contentsOf: [entry])
    }

    public func add(contentsOf entries: [RequestEntry]) async throws {
        guard !entries.isEmpty else { return }
        try await persistence.performBackgroundTask { context in
            for entry in entries {
                try RequestRecord.insert(entry, into: context)
            }
            try context.save()
        }
    }

    public func requestDates(since date: Date) async throws -> [Date] {
        try await persistence.performBackgroundTask { context in
            // Fetch only the date column as dictionaries: no managed objects, no faulting.
            let request = NSFetchRequest<NSDictionary>(entityName: RequestRecord.entityName)
            request.resultType = .dictionaryResultType
            request.propertiesToFetch = ["date"]
            request.predicate = NSPredicate(format: "date >= %@", date as NSDate)
            request.sortDescriptors = [NSSortDescriptor(key: "date", ascending: true)]
            return try context.fetch(request).compactMap { $0["date"] as? Date }
        }
    }

    public func recentEntries(limit: Int) async throws -> [RequestEntry] {
        try await persistence.performBackgroundTask { context in
            let request = RequestRecord.fetchRequest()
            request.sortDescriptors = [NSSortDescriptor(key: "date", ascending: false)]
            request.fetchLimit = limit
            return try context.fetch(request).map(\.entry)
        }
    }

    public func deleteEntries(before date: Date) async throws {
        try await delete(before: date)
    }

    public func deleteAll() async throws {
        try await delete(before: nil)
    }

    /// Fetch-and-delete rather than NSBatchDeleteRequest: the table is small and it needs no
    /// persistent-history merge pipeline to keep other contexts in sync.
    /// Takes the Sendable cutoff date (not an NSPredicate) and builds the predicate inside the context.
    private func delete(before date: Date?) async throws {
        try await persistence.performBackgroundTask { context in
            let request = RequestRecord.fetchRequest()
            request.predicate = date.map { NSPredicate(format: "date < %@", $0 as NSDate) }
            request.includesPropertyValues = false
            for record in try context.fetch(request) {
                context.delete(record)
            }
            if context.hasChanges {
                try context.save()
            }
        }
    }
}
