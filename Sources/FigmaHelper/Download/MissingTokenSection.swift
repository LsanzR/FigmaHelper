import SwiftUI

struct MissingTokenSection: View {
    var body: some View {
        Section {
            LabeledContent {
                SettingsLink {
                    Text("Open Settings…")
                }
            } label: {
                Label("Add your Figma token to start", systemImage: "key")
            }
        }
    }
}
