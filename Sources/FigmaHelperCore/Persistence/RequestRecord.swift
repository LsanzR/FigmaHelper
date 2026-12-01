import CoreData

/// Managed object for one request. Confined to the context that fetched it;
/// convert with `entry` before handing data to other code.
@objc(RequestRecord)
final class RequestRecord: NSManagedObject {
    static let entityName = "RequestRecord"

    @NSManaged var id: UUID
    @NSManaged var date: Date
    @NSManaged var fileKey: String?
    @NSManaged var nodeId: String?
    @NSManaged var fileSlug: String?
    @NSManaged var statusCode: NSNumber?
    @NSManaged var savedFilePath: String?
    @NSManaged var byteCount: NSNumber?

    @nonobjc static func fetchRequest() -> NSFetchRequest<RequestRecord> {
        NSFetchRequest<RequestRecord>(entityName: entityName)
    }

    /// Inserts through the context's own model, avoiding entity lookups by class name.
    static func insert(_ entry: RequestEntry, into context: NSManagedObjectContext) throws {
        guard let entity = NSEntityDescription.entity(forEntityName: entityName, in: context) else {
            throw PersistenceError.missingEntity(entityName)
        }
        let record = RequestRecord(entity: entity, insertInto: context)
        record.id = entry.id
        record.date = entry.date
        record.fileKey = entry.link?.fileKey
        record.nodeId = entry.link?.nodeId
        record.fileSlug = entry.link?.fileSlug
        record.statusCode = entry.statusCode.map { NSNumber(value: $0) }
        record.savedFilePath = entry.savedFile?.path(percentEncoded: false)
        record.byteCount = entry.byteCount.map { NSNumber(value: $0) }
    }

    var entry: RequestEntry {
        let link: FigmaLink? = if let fileKey, let nodeId {
            FigmaLink(fileKey: fileKey, nodeId: nodeId, fileSlug: fileSlug)
        } else {
            nil
        }
        return RequestEntry(
            id: id,
            date: date,
            link: link,
            statusCode: statusCode?.intValue,
            savedFile: savedFilePath.map { URL(filePath: $0) },
            byteCount: byteCount?.int64Value
        )
    }
}
