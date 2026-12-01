import SwiftUI

struct TokenSection: View {
    @Environment(TokenSettingsViewModel.self) private var viewModel

    var body: some View {
        @Bindable var viewModel = viewModel

        Section {
            SecureField("Personal access token", text: $viewModel.draft)
            LabeledContent {
                HStack(spacing: Metrics.spacingS) {
                    if viewModel.hasSavedToken {
                        Button("Remove", role: .destructive, action: viewModel.remove)
                    }
                    Button("Save to Keychain", action: viewModel.save)
                        .disabled(!viewModel.hasDraft || viewModel.isSaved)
                }
            } label: {
                if viewModel.isSaved {
                    Label("Stored in your Keychain", systemImage: "checkmark.seal.fill")
                } else if viewModel.hasDraft {
                    Label("Not saved yet", systemImage: "exclamationmark.circle")
                } else {
                    Label("No token", systemImage: "key")
                }
            }
            if let errorMessage = viewModel.errorMessage {
                Label(errorMessage, systemImage: "xmark.octagon.fill")
                    .foregroundStyle(.red)
            }
        } header: {
            Text("Figma Token")
        }
    }
}
