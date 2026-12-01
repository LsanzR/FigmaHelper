import FigmaHelperCore
import Foundation

/// Composition root: builds the live dependency graph once and hands ViewModels their protocols.
final class AppContainer {
    let downloadViewModel: DownloadViewModel
    let budgetViewModel: BudgetViewModel
    let tokenSettingsViewModel: TokenSettingsViewModel

    init() {
        // If the SQLite store can't be opened, keep the app usable with an in-memory history.
        let persistence: PersistenceController
        var startupError: String?
        do {
            persistence = try PersistenceController(store: .onDisk)
        } catch {
            startupError = userMessage(for: error)
            do {
                persistence = try PersistenceController(store: .inMemory)
            } catch {
                fatalError("Core Data couldn't create even an in-memory store: \(error)")
            }
        }

        let preferences = UserDefaultsPreferences()
        let tokenSession = TokenSession(store: KeychainTokenStore())
        let budget = BudgetStore(
            history: CoreDataRequestHistory(persistence: persistence),
            preferences: preferences,
            legacyImporter: LegacyUsageImporter(),
            startupError: startupError
        )

        downloadViewModel = DownloadViewModel(
            downloader: FigmaClient(),
            fileSystem: LiveFileSystem(),
            preferences: preferences,
            tokenSession: tokenSession,
            budget: budget
        )
        budgetViewModel = BudgetViewModel(store: budget)
        tokenSettingsViewModel = TokenSettingsViewModel(session: tokenSession)
    }
}
