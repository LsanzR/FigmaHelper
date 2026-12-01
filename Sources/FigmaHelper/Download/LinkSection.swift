import SwiftUI

struct LinkSection: View {
    @Environment(DownloadViewModel.self) private var viewModel

    var body: some View {
        @Bindable var viewModel = viewModel

        Section {
            HStack(spacing: Metrics.spacingS) {
                TextField("Link", text: $viewModel.linkText, prompt: Text(verbatim: "https://www.figma.com/design/…?node-id=454-2336"))
                PasteButton(payloadType: String.self, onPaste: viewModel.pasteLink)
                    .labelStyle(.iconOnly)
            }
            LinkStatusView(link: viewModel.link, errorMessage: viewModel.linkErrorMessage)
        } header: {
            Text("Figma Link")
        } footer: {
            Text("In Figma, right click a section or frame → Copy link to selection.")
                .foregroundStyle(.secondary)
        }
    }
}
