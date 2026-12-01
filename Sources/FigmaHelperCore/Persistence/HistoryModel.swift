import CoreData

/// The Core Data model, defined in code: SwiftPM command-line builds don't compile `.xcdatamodeld` bundles.
enum HistoryModel {
    /// One shared instance. Several model instances in one process (e.g. parallel tests) make Core Data
    /// fail with "Failed to find a unique match for an NSEntityDescription".
    ///
    /// `nonisolated(unsafe)`: NSManagedObjectModel isn't annotated Sendable, but it is never mutated after
    /// this initializer and Apple documents models as safe to read from any thread once in use.
    nonisolated(unsafe) static let shared: NSManagedObjectModel = makeModel()

    private static func makeModel() -> NSManagedObjectModel {
        let entity = NSEntityDescription()
        entity.name = RequestRecord.entityName
        entity.managedObjectClassName = NSStringFromClass(RequestRecord.self)

        let id = attribute("id", .UUIDAttributeType, optional: false)
        let date = attribute("date", .dateAttributeType, optional: false)
        entity.properties = [
            id,
            date,
            attribute("fileKey", .stringAttributeType),
            attribute("nodeId", .stringAttributeType),
            attribute("fileSlug", .stringAttributeType),
            attribute("statusCode", .integer32AttributeType),
            attribute("savedFilePath", .stringAttributeType),
            attribute("byteCount", .integer64AttributeType),
        ]
        // Every budget query filters and sorts by date.
        entity.indexes = [
            NSFetchIndexDescription(name: "byDate", elements: [NSFetchIndexElementDescription(property: date, collationType: .binary)]),
        ]
        entity.uniquenessConstraints = [["id"]]

        let model = NSManagedObjectModel()
        model.entities = [entity]
        return model
    }

    private static func attribute(_ name: String, _ type: NSAttributeType, optional: Bool = true) -> NSAttributeDescription {
        let attribute = NSAttributeDescription()
        attribute.name = name
        attribute.attributeType = type
        attribute.isOptional = optional
        return attribute
    }
}
