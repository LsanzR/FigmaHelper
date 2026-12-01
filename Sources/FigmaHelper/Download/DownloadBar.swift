import SwiftUI

/// Bottom bar that keeps the main action and its result visible while the form scrolls.
struct DownloadBar: View {
    @Environment(DownloadViewModel.self) private var viewModel

    var body: some View {
        VStack(spacing: 0) {
            Divider()
            HStack(spacing: Metrics.spacingM) {
                DownloadStatusView(status: viewModel.status)
                Spacer(minLength: Metrics.spacingS)
                if viewModel.status == .running {
                    Button("Cancel", role: .cancel, action: viewModel.cancel)
                        .controlSize(.large)
                        .keyboardShortcut(.cancelAction)
                }
                Button("Download JSON", systemImage: "arrow.down.doc", action: viewModel.download)
                    .buttonStyle(.borderedProminent)
                    .controlSize(.large)
                    .keyboardShortcut(.return, modifiers: .command)
                    .disabled(!viewModel.canDownload)
                    .help("Download the node JSON (⌘↩)")
            }
            .padding(Metrics.spacingL)
        }
        .background(.bar)
    }
}
