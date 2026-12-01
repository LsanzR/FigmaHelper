import Foundation
import Observation

/// Settings feature: edit, save and remove the Figma token.
@Observable
final class TokenSettingsViewModel {
    var draft: String
    private(set) var errorMessage: String?

    private let session: TokenSession

    init(session: TokenSession) {
        self.session = session
        draft = session.savedToken ?? session.environmentToken ?? ""
    }

    private var trimmedDraft: String { draft.trimmingCharacters(in: .whitespacesAndNewlines) }

    var hasDraft: Bool { !trimmedDraft.isEmpty }
    var hasSavedToken: Bool { session.savedToken != nil }
    var isSaved: Bool { hasSavedToken && session.savedToken == trimmedDraft }

    func save() {
        guard hasDraft else { return }
        draft = trimmedDraft
        errorMessage = session.save(trimmedDraft) ? nil : String(localized: "Couldn't save the token to the Keychain.")
    }

    func remove() {
        session.remove()
        draft = ""
        errorMessage = nil
    }
}
