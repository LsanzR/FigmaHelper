import CoreData
import os

/// Owns the Core Data stack. Created through dependency injection (no singleton) so tests can use
/// an in-memory store.
public final class PersistenceController: Sendable {
    public enum Store: Sendable {
        /// SQLite at ~/Library/Application Support/FigmaHelper/History.sqlite.
        case onDisk
        case sqlite(URL)
        /// For tests and as a fallback when the on-disk store can't be opened.
        case inMemory

        var isOnDisk: Bool {
            if case .inMemory = self { false } else { true }
        }
    }

    let container: NSPersistentContainer

    public init(store: Store = .onDisk) throws(PersistenceError) {
        let container = NSPersistentContainer(name: "History", managedObjectModel: HistoryModel.shared)

        let url: URL
        switch store {
        case .inMemory:
            // SQLite on /dev/null is an in-memory database with the same semantics as the on-disk store
            // (uniqueness constraints, batch requests), unlike NSInMemoryStoreType.
            url = URL(filePath: "/dev/null")
        case .sqlite(let storeURL):
            url = storeURL
        case .onDisk:
            url = Self.defaultStoreURL
        }
        if store.isOnDisk {
            try? FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
        }
        let description = NSPersistentStoreDescription(url: url)
        description.type = NSSQLiteStoreType
        // Lightweight migration for future model versions.
        description.shouldMigrateStoreAutomatically = true
        description.shouldInferMappingModelAutomatically = true
        // Load synchronously: a local store opens in milliseconds, and the UI shouldn't start without it.
        description.shouldAddStoreAsynchronously = false
        container.persistentStoreDescriptions = [description]

        let loadError = OSAllocatedUnfairLock<(any Error)?>(initialState: nil)
        container.loadPersistentStores { _, error in
            loadError.withLock { $0 = error }
        }
        if let error = loadError.withLock({ $0 }) {
            throw .storeLoadFailed(error.localizedDescription)
        }

        // Only background contexts write, so the view context just needs to pick up their saves.
        container.viewContext.name = "ViewContext"
        container.viewContext.automaticallyMergesChangesFromParent = true
        container.viewContext.mergePolicy = NSMergePolicy.mergeByPropertyStoreTrump
        self.container = container
    }

    public static var defaultStoreURL: URL {
        URL.applicationSupportDirectory.appending(path: "FigmaHelper/History.sqlite")
    }

    /// Runs `block` on a fresh, named background context.
    func performBackgroundTask<T: Sendable>(_ block: @escaping @Sendable (NSManagedObjectContext) throws -> T) async throws -> T {
        try await container.performBackgroundTask { context in
            context.name = "BackgroundContext"
            context.transactionAuthor = "FigmaHelper"
            // `id` is unique: a re-inserted entry updates the stored one instead of failing the save.
            context.mergePolicy = NSMergePolicy.mergeByPropertyObjectTrump
            return try block(context)
        }
    }
}
