import FigmaHelperCore
import Foundation

/// Returns a canned result, or suspends until cancelled when `waitsForCancellation` is set.
struct StubDownloader: NodeDownloading {
    enum Behavior: Sendable {
        case succeed(byteCount: Int64)
        case fail(FigmaError)
        case waitForCancellation
    }

    let behavior: Behavior

    func downloadNodes(of link: FigmaLink, token: String, to destination: URL, prettyPrint: Bool) async throws -> DownloadResult {
        switch behavior {
        case .succeed(let byteCount):
            return DownloadResult(fileURL: destination, byteCount: byteCount, duration: .milliseconds(5))
        case .fail(let error):
            throw error
        case .waitForCancellation:
            try await Task.sleep(for: .seconds(60))
            throw CancellationError()
        }
    }
}
