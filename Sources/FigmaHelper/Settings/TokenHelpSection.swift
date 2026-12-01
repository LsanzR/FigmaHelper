import SwiftUI

struct TokenHelpSection: View {
    var body: some View {
        Section("How to Get a Token") {
            VStack(alignment: .leading, spacing: Metrics.spacingS) {
                Text("1. In Figma, open **Settings → Security → Personal access tokens** and generate a new token.")
                Text("2. Give it a name and an expiration date.")
                Text("3. Enable these scopes:")
                VStack(alignment: .leading, spacing: Metrics.spacingXS) {
                    Text("• `file_content:read`: **required**. Node structure, positions and styles.")
                    Text("• `file_metadata:read`: file name, last modified date.")
                    Text("• `library_content:read`: published components and styles.")
                }
                .padding(.leading, Metrics.spacingL)
                Text("4. Copy it straight away, because Figma shows it only once. Paste it above and save it.")
            }
            .textSelection(.enabled)
        }
    }
}
