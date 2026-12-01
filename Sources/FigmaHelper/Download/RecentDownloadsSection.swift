import SwiftUI

/// The latest requests from the Core Data history, so a node can be downloaded again or found in Finder.
struct RecentDownloadsSection: View {
    @Environment(DownloadViewModel.self) private var viewModel

    var body: some View {
        if !viewModel.recentDownloads.isEmpty {
            Section("Recent Requests") {
                ForEach(viewModel.recentDownloads) { entry in
                    RecentDownloadRow(entry: entry)
                }
            }
        }
    }
}
