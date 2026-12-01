import Foundation

/// File checks and Finder integration, kept behind a protocol so ViewModels don't import AppKit.
protocol FileSystemServicing {
    func fileExists(at url: URL) -> Bool
    func reveal(_ url: URL)
}
