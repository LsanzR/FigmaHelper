import Foundation

public struct DownloadResult: Equatable, Sendable {
    public let fileURL: URL
    public let byteCount: Int64
    public let duration: Duration

    public init(fileURL: URL, byteCount: Int64, duration: Duration) {
        self.fileURL = fileURL
        self.byteCount = byteCount
        self.duration = duration
    }
}
