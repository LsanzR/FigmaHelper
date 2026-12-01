import SwiftUI

@main
struct FigmaHelperApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    @State private var container = AppContainer()

    var body: some Scene {
        Window("Figma Helper", id: "main") {
            DownloadView()
                .environment(container.downloadViewModel)
                .environment(container.budgetViewModel)
        }
        .defaultSize(width: 560, height: 760)
        .windowResizability(.contentMinSize)

        Settings {
            SettingsView()
                .environment(container.tokenSettingsViewModel)
        }
    }
}
