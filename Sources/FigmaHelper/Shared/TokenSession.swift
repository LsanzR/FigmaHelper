import FigmaHelperCore
import Foundation
import Observation

/// The token the app uses, shared by the Settings window and the main window.
@Observable
final class TokenSession {
    private(set) var savedToken: String?
    /// From `FIGMA_TOKEN` when launched from a terminal; used only while nothing is saved.
    let environmentToken: String?

    @ObservationIgnored private let store: any TokenStoring

    init(store: any TokenStoring, environment: [String: String] = ProcessInfo.processInfo.environment) {
        self.store = store
        savedToken = store.loadToken()
        environmentToken = environment["FIGMA_TOKEN"].flatMap { $0.isEmpty ? nil : $0 }
    }

    var activeToken: String? { savedToken ?? environmentToken }

    /// Returns false if the Keychain refused the write.
    func save(_ token: String) -> Bool {
        guard store.saveToken(token) else { return false }
        savedToken = token
        return true
    }

    func remove() {
        store.deleteToken()
        savedToken = nil
    }
}
