import SwiftUI

struct DestinationSection: View {
    @Environment(DownloadViewModel.self) private var viewModel
    @State private var isChoosingFolder = false

    var body: some View {
        @Bindable var viewModel = viewModel

        Section("Save To") {
            LabeledContent("Folder") {
                HStack(spacing: Metrics.spacingS) {
                    Text(viewModel.outputDirectory?.path(percentEncoded: false) ?? String(localized: "None selected"))
                        .lineLimit(1)
                        .truncationMode(.head)
                        .foregroundStyle(viewModel.outputDirectory == nil ? .secondary : .primary)
                        .help(viewModel.outputDirectory?.path(percentEncoded: false) ?? "")
                    Button("Choose…", action: chooseFolder)
                }
            }
            TextField(
                "File name",
                text: $viewModel.fileName,
                prompt: Text(verbatim: viewModel.link?.suggestedFileName ?? "edit-profile-sheet.json")
            )
            Toggle(isOn: $viewModel.prettyPrint) {
                Text("Pretty-print JSON")
                Text("Easier to read, slower on large files.")
            }
        }
        .fileImporter(
            isPresented: $isChoosingFolder,
            allowedContentTypes: [.folder],
            onCompletion: viewModel.folderPicked
        )
    }

    private func chooseFolder() {
        isChoosingFolder = true
    }
}
