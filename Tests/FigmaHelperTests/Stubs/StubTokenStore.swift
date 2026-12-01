import FigmaHelperCore
import os

/// Thread-safe in-memory token store.
final class StubTokenStore: TokenStoring {
    private let token: OSAllocatedUnfairLock<String?>
    private let refusesWrites: Bool

    init(token: String? = nil, refusesWrites: Bool = false) {
        self.token = OSAllocatedUnfairLock(initialState: token)
        self.refusesWrites = refusesWrites
    }

    func loadToken() -> String? {
        token.withLock { $0 }
    }

    func saveToken(_ newToken: String) -> Bool {
        guard !refusesWrites else { return false }
        token.withLock { $0 = newToken }
        return true
    }

    func deleteToken() {
        token.withLock { $0 = nil }
    }
}
