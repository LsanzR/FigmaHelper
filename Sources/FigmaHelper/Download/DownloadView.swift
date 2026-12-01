import SwiftUI

/// Main window: link → destination → budget → recent downloads, with the action pinned to the bottom.
struct DownloadView: View {
    @Environment(DownloadViewModel.self) private var viewModel

    var body: some View {
        @Bindable var viewModel = viewModel

        Form {
            if !viewModel.hasToken {
                MissingTokenSection()
            }
            LinkSection()
            DestinationSection()
            BudgetSection()
            RecentDownloadsSection()
        }
        .formStyle(.grouped)
        .frame(minWidth: Metrics.windowMinWidth, minHeight: Metrics.windowMinHeight)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            DownloadBar()
        }
        .task {
            await viewModel.loadHistory()
        }
        .alert(alertTitle, item: $viewModel.pendingConfirmation) { confirmation in
            Button(role: .destructive) {
                viewModel.confirm(confirmation)
            } label: {
                Text(confirmation.confirmLabel)
            }
            Button("Cancel", role: .cancel) {}
        } message: { confirmation in
            Text(confirmation.message)
        }
    }

    private var alertTitle: LocalizedStringResource {
        viewModel.pendingConfirmation?.title ?? ""
    }
}
