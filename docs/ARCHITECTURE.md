# Architecture

**Clean Architecture (light) + MVVM.** Swift 6 language mode with approachable concurrency
(`NonisolatedNonsendingByDefault`, `InferIsolatedConformances`); the app target is MainActor by default.

```
Sources/FigmaHelperCore/        Domain + data. No SwiftUI, everything Sendable, fully unit tested.
  Link/         FigmaLink parsing (URL → file key + node id)
  API/          FigmaAPI (request/response), FigmaClient, NodeDownloading protocol
  Budget/       Plan, Seat, RateLimit table, UsageLog maths, BudgetEstimate
  Persistence/  Core Data: PersistenceController, programmatic model, RequestRecord,
                CoreDataRequestHistory (RequestHistoryRepository), LegacyUsageImporter
  Security/     KeychainTokenStore (TokenStoring protocol)
Sources/FigmaHelper/            Presentation (MVVM)
  App/          FigmaHelperApp, AppContainer (composition root, the only place concrete types meet)
  Shared/       TokenSession, BudgetStore (shared state), PreferencesStoring, FileSystemServicing,
                userMessage(for:) error mapping
  Download/     DownloadViewModel + views (link, destination, bottom bar, recent requests)
  Budget/       BudgetViewModel + views (plan/seat, usage gauge, calculator)
  Settings/     TokenSettingsViewModel + views
Tests/FigmaHelperCoreTests/     Parsing, API, budget maths, Core Data (in-memory SQLite), legacy import
Tests/FigmaHelperTests/         ViewModels/stores with stubbed protocols (success, failure, cancellation)
```

Dependency rule: Views → ViewModels → protocols (`NodeDownloading`, `RequestHistoryRepository`,
`TokenStoring`, `PreferencesStoring`, `FileSystemServicing`) ← implementations wired in `AppContainer`.

## Persistence

| Data | Where | Why |
|---|---|---|
| Request history (date, link, HTTP status, saved file, size) | Core Data, `~/Library/Application Support/FigmaHelper/History.sqlite` | Grows over time, queried by date for the budget, shown as "Recent Requests" |
| Figma token | Keychain | Secret |
| Output folder, plan, seat, pretty-print | UserDefaults | Four scalar preferences |

The Core Data model is defined in code (`HistoryModel`), because SwiftPM command-line builds don't compile
`.xcdatamodeld`. All reads and writes run on background contexts and return `RequestEntry` values; managed
objects never leave their context. History older than 90 days is pruned at launch. A legacy `usage.json`
is imported once and renamed to `usage.json.imported`. If the SQLite store can't be opened, the app falls
back to an in-memory store and says so in the budget section.

## Tests

```sh
swift test
```

- `Tests/FigmaHelperCoreTests`: link parsing, API request/response handling, rate-limit maths,
  Core Data history (in-memory SQLite) and the legacy import.
- `Tests/FigmaHelperTests`: ViewModels and stores with stubbed protocols (success, failure,
  rate limiting, cancellation).

## Rate limits

The Tier 1 table lives in `RateLimit.tier1(plan:seat:)` in
`Sources/FigmaHelperCore/Budget/RateLimit.swift`. Update it there if Figma changes its limits.
