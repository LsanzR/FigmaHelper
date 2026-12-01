import Foundation

/// Boundary for fetching node JSON from Figma, so ViewModels can be tested with a stub.
public protocol NodeDownloading: Sendable {
    func downloadNodes(of link: FigmaLink, token: String, to destination: URL, prettyPrint: Bool) async throws -> DownloadResult
}

extension FigmaClient: NodeDownloading {}
