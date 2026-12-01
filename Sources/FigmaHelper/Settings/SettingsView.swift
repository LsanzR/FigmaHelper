import SwiftUI

/// Settings window (⌘,). The token is set once, so it lives here rather than in the main window.
struct SettingsView: View {
    var body: some View {
        Form {
            TokenSection()
            TokenHelpSection()
        }
        .formStyle(.grouped)
        .frame(width: Metrics.settingsWidth)
        .fixedSize(horizontal: false, vertical: true)
    }
}
