import Foundation

/// One request sent to Figma. A Sendable value (DAO) so managed objects never leave their context.
public struct RequestEntry: Identifiable, Equatable, Sendable {
    public let id: UUID
    public let date: Date
    /// nil for entries imported from the old usage.json, which only stored timestamps.
    public let link: FigmaLink?
    /// HTTP status, or nil when unknown.
    public let statusCode: Int?
    /// Where the JSON was saved, when the download succeeded.
    public let savedFile: URL?
    public let byteCount: Int64?

    public init(
        id: UUID = UUID(),
        date: Date,
        link: FigmaLink?,
        statusCode: Int?,
        savedFile: URL? = nil,
        byteCount: Int64? = nil
    ) {
        self.id = id
        self.date = date
        self.link = link
        self.statusCode = statusCode
        self.savedFile = savedFile
        self.byteCount = byteCount
    }

    public var succeeded: Bool { savedFile != nil }
}
