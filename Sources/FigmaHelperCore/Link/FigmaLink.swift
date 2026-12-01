import Foundation

/// A parsed Figma "Copy link to selection" URL.
///
/// `https://www.figma.com/design/AbCdEfGh1234567890XyZq/My-App?node-id=454-2336`
/// becomes `fileKey == "AbCdEfGh1234567890XyZq"` and `nodeId == "454:2336"`.
public struct FigmaLink: Equatable, Sendable {
    public let fileKey: String
    /// Node id in REST API format (colon separated), e.g. `454:2336`.
    public let nodeId: String
    /// File name slug from the URL path, used to suggest an output file name.
    public let fileSlug: String?

    public init(fileKey: String, nodeId: String, fileSlug: String? = nil) {
        self.fileKey = fileKey
        self.nodeId = nodeId
        self.fileSlug = fileSlug
    }

    private static let fileKinds: Set<String> = ["design", "file", "proto", "board", "slides", "deck"]

    public static func parse(_ raw: String) throws(FigmaLinkError) -> FigmaLink {
        let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, let components = URLComponents(string: trimmed), let host = components.host else {
            throw .notAURL
        }
        guard host == "figma.com" || host.hasSuffix(".figma.com") else {
            throw .notFigma
        }

        let parts = components.path.split(separator: "/").map(String.init)
        guard let kindIndex = parts.firstIndex(where: fileKinds.contains), parts.indices.contains(kindIndex + 1) else {
            throw .missingFileKey
        }

        var fileKey = parts[kindIndex + 1]
        var nameIndex = kindIndex + 2
        // Branch links look like /design/:mainKey/branch/:branchKey/:name; the branch key is the one to query.
        if parts.indices.contains(kindIndex + 3), parts[kindIndex + 2] == "branch" {
            fileKey = parts[kindIndex + 3]
            nameIndex = kindIndex + 4
        }

        guard let rawNode = components.queryItems?.first(where: { $0.name == "node-id" })?.value, !rawNode.isEmpty else {
            throw .missingNodeId
        }

        // URLs write node ids as "454-2336"; the REST API expects "454:2336".
        return FigmaLink(
            fileKey: fileKey,
            nodeId: rawNode.replacing("-", with: ":"),
            fileSlug: parts.indices.contains(nameIndex) ? parts[nameIndex] : nil
        )
    }

    /// For example `My-App_454-2336.json`.
    public var suggestedFileName: String {
        let node = nodeId.replacing(":", with: "-").replacing(";", with: "_")
        let base = fileSlug.flatMap { $0.isEmpty ? nil : $0 } ?? fileKey
        return "\(base)_\(node).json"
    }
}
