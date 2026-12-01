import FigmaHelperCore
import SwiftUI

struct DownloadStatusView: View {
    @Environment(DownloadViewModel.self) private var viewModel
    let status: DownloadStatus

    var body: some View {
        switch status {
        case .idle:
            EmptyView()
        case .running:
            HStack(spacing: Metrics.spacingS) {
                ProgressView()
                    .controlSize(.small)
                Text("Downloading…")
                    .foregroundStyle(.secondary)
            }
        case .succeeded(let result):
            HStack(spacing: Metrics.spacingS) {
                Label {
                    Text("Saved \(result.fileURL.lastPathComponent) · \(Text(result.byteCount, format: .byteCount(style: .file))) · \(Text(result.duration, format: .units(allowed: [.seconds, .milliseconds], width: .abbreviated, maximumUnitCount: 1)))")
                        .lineLimit(1)
                        .truncationMode(.middle)
                } icon: {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundStyle(.green)
                }
                Button("Show in Finder", systemImage: "folder", action: viewModel.revealDownloadedFile)
                    .labelStyle(.iconOnly)
                    .buttonStyle(.borderless)
                    .help("Show in Finder")
            }
        case .failed(let message):
            Label {
                Text(message)
                    .lineLimit(3)
                    .textSelection(.enabled)
            } icon: {
                Image(systemName: "xmark.octagon.fill")
                    .foregroundStyle(.red)
            }
        }
    }
}
