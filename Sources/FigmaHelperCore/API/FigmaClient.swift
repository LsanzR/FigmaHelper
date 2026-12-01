import Foundation

/// Downloads node JSON from Figma straight to disk.
public struct FigmaClient: Sendable {
    private let session: URLSession

    public init(session: URLSession = .shared) {
        self.session = session
    }

    public func downloadNodes(of link: FigmaLink, token: String, to destination: URL, prettyPrint: Bool) async throws -> DownloadResult {
        let request = try FigmaAPI.nodesRequest(for: link, token: token)
        let clock = ContinuousClock()
        let start = clock.now

        // Streams the body to a temp file; the async API leaves deleting it to us.
        let (tempURL, response) = try await session.download(for: request)
        let byteCount = try await Self.store(tempURL, response: response, at: destination, prettyPrint: prettyPrint)

        return DownloadResult(fileURL: destination, byteCount: byteCount, duration: start.duration(to: clock.now))
    }

    /// File IO and optional JSON re-encoding can take a while on big files, so this runs
    /// on the concurrent pool instead of the caller's (main) actor.
    @concurrent
    private static func store(_ tempURL: URL, response: URLResponse, at destination: URL, prettyPrint: Bool) async throws -> Int64 {
        let fileManager = FileManager.default
        defer { try? fileManager.removeItem(at: tempURL) }

        guard let http = response as? HTTPURLResponse else { throw FigmaError.invalidResponse }
        let isSuccess = (200..<300).contains(http.statusCode)
        if let error = FigmaAPI.error(for: http, body: isSuccess ? nil : try? Data(contentsOf: tempURL)) {
            throw error
        }

        if prettyPrint {
            let data = try Data(contentsOf: tempURL)
            guard let object = try? JSONSerialization.jsonObject(with: data) else { throw FigmaError.invalidJSON }
            let pretty = try JSONSerialization.data(withJSONObject: object, options: [.prettyPrinted, .sortedKeys, .withoutEscapingSlashes])
            try pretty.write(to: destination, options: .atomic)
        } else {
            if fileManager.fileExists(atPath: destination.path(percentEncoded: false)) {
                try fileManager.removeItem(at: destination)
            }
            try fileManager.moveItem(at: tempURL, to: destination)
        }

        let size = try destination.resourceValues(forKeys: [.fileSizeKey]).fileSize ?? 0
        return Int64(size)
    }
}
