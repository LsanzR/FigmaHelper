import Foundation
@testable import FigmaHelper

final class StubFileSystem: FileSystemServicing {
    var existingFiles: Set<URL> = []
    private(set) var revealed: [URL] = []

    func fileExists(at url: URL) -> Bool {
        existingFiles.contains(url)
    }

    func reveal(_ url: URL) {
        revealed.append(url)
    }
}
