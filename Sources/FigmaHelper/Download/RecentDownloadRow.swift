import FigmaHelperCore
import SwiftUI

struct RecentDownloadRow: View {
    @Environment(DownloadViewModel.self) private var viewModel
    let entry: RequestEntry

    var body: some View {
        LabeledContent {
            HStack(spacing: Metrics.spacingXS) {
                Button("Use Link Again", systemImage: "arrow.uturn.backward", action: reuse)
                    .disabled(entry.link == nil)
                Button("Show in Finder", systemImage: "folder", action: reveal)
                    .disabled(!viewModel.canReveal(entry))
            }
            .labelStyle(.iconOnly)
            .buttonStyle(.borderless)
        } label: {
            Label {
                Text(verbatim: title)
                    .lineLimit(1)
                    .truncationMode(.middle)
                Text("\(entry.date, format: .relative(presentation: .named))\(statusSuffix)")
            } icon: {
                Image(systemName: entry.succeeded ? "checkmark.circle.fill" : "xmark.octagon.fill")
                    .foregroundStyle(entry.succeeded ? .green : .red)
                    .accessibilityLabel(entry.succeeded ? Text("Succeeded") : Text("Failed"))
            }
        }
    }

    private var title: String {
        entry.savedFile?.lastPathComponent ?? entry.link?.nodeId ?? String(localized: "Imported request")
    }

    private var statusSuffix: String {
        guard !entry.succeeded, let status = entry.statusCode else { return "" }
        return " · \(status)"
    }

    private func reuse() {
        viewModel.reuse(entry)
    }

    private func reveal() {
        viewModel.reveal(entry)
    }
}
