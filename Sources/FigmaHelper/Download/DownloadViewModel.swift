import FigmaHelperCore
import Foundation
import Observation

/// Main-window feature: link → destination → download, plus recent downloads.
@Observable
final class DownloadViewModel {
    var linkText = ""
    /// Empty means "use the name suggested from the link".
    var fileName = ""
    var outputDirectory: URL? {
        didSet { preferences.outputDirectory = outputDirectory }
    }
    var prettyPrint: Bool {
        didSet { preferences.prettyPrint = prettyPrint }
    }

    private(set) var status: DownloadStatus = .idle
    var pendingConfirmation: PendingConfirmation?

    /// Exposed so tests can await the in-flight download.
    @ObservationIgnored private(set) var downloadTask: Task<Void, Never>?

    @ObservationIgnored private let downloader: any NodeDownloading
    @ObservationIgnored private let fileSystem: any FileSystemServicing
    @ObservationIgnored private let preferences: any PreferencesStoring
    @ObservationIgnored private let now: () -> Date
    private let tokenSession: TokenSession
    private let budget: BudgetStore

    init(
        downloader: any NodeDownloading,
        fileSystem: any FileSystemServicing,
        preferences: any PreferencesStoring,
        tokenSession: TokenSession,
        budget: BudgetStore,
        now: @escaping () -> Date = { .now }
    ) {
        self.downloader = downloader
        self.fileSystem = fileSystem
        self.preferences = preferences
        self.tokenSession = tokenSession
        self.budget = budget
        self.now = now
        outputDirectory = preferences.outputDirectory
        prettyPrint = preferences.prettyPrint
    }

    // MARK: - Derived state

    var hasToken: Bool { tokenSession.activeToken != nil }

    /// nil while the link field is empty.
    var linkParseResult: Result<FigmaLink, FigmaLinkError>? {
        guard !linkText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return nil }
        return Result { () throws(FigmaLinkError) in try FigmaLink.parse(linkText) }
    }

    var link: FigmaLink? { try? linkParseResult?.get() }

    var linkErrorMessage: String? {
        guard case .failure(let error) = linkParseResult else { return nil }
        return userMessage(for: error)
    }

    var resolvedFileName: String? {
        let typed = fileName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let name = typed.isEmpty ? link?.suggestedFileName : typed else { return nil }
        return name.lowercased().hasSuffix(".json") ? name : "\(name).json"
    }

    var destinationURL: URL? {
        guard let outputDirectory, let resolvedFileName else { return nil }
        return outputDirectory.appending(path: resolvedFileName, directoryHint: .notDirectory)
    }

    var canDownload: Bool {
        status != .running && hasToken && link != nil && destinationURL != nil && budget.isLoaded
    }

    var recentDownloads: [RequestEntry] { budget.recentEntries }

    // MARK: - Intents

    func loadHistory() async {
        await budget.load()
    }

    /// Download button: checks the 429 back-off, the budget and overwriting before sending.
    func download() {
        guard canDownload else { return }
        if let blockedUntil = budget.blockedUntil, blockedUntil > now() {
            status = .failed(String(localized: "Figma asked to wait until \(blockedUntil.formatted(date: .omitted, time: .standard))."))
        } else if budget.snapshot(at: now()).remaining == 0 {
            pendingConfirmation = .overBudget(budget.limit)
        } else {
            confirmOverwriteOrStart()
        }
    }

    func confirm(_ confirmation: PendingConfirmation) {
        switch confirmation {
        case .overBudget: confirmOverwriteOrStart()
        case .overwrite: startDownload()
        }
    }

    func cancel() {
        downloadTask?.cancel()
        downloadTask = nil
        status = .idle
    }

    func folderPicked(_ result: Result<URL, any Error>) {
        switch result {
        case .success(let url): outputDirectory = url
        case .failure(let error): status = .failed(userMessage(for: error))
        }
    }

    func pasteLink(_ strings: [String]) {
        if let first = strings.first { linkText = first }
    }

    func revealDownloadedFile() {
        guard case .succeeded(let result) = status else { return }
        fileSystem.reveal(result.fileURL)
    }

    func reveal(_ entry: RequestEntry) {
        guard let file = entry.savedFile, fileSystem.fileExists(at: file) else { return }
        fileSystem.reveal(file)
    }

    func canReveal(_ entry: RequestEntry) -> Bool {
        entry.savedFile.map(fileSystem.fileExists(at:)) ?? false
    }

    /// Fills the link field from a past request so it can be downloaded again.
    func reuse(_ entry: RequestEntry) {
        guard let link = entry.link else { return }
        let slug = link.fileSlug ?? "file"
        let node = link.nodeId.replacing(":", with: "-")
        linkText = "https://www.figma.com/design/\(link.fileKey)/\(slug)?node-id=\(node)"
        fileName = ""
    }

    // MARK: - Private

    private func confirmOverwriteOrStart() {
        guard let destinationURL else { return }
        if fileSystem.fileExists(at: destinationURL) {
            pendingConfirmation = .overwrite(fileName: destinationURL.lastPathComponent)
        } else {
            startDownload()
        }
    }

    private func startDownload() {
        guard let link, let destinationURL, let token = tokenSession.activeToken else { return }
        downloadTask?.cancel()
        status = .running

        let prettyPrint = prettyPrint
        downloadTask = Task { [weak self, downloader] in
            do {
                let result = try await downloader.downloadNodes(of: link, token: token, to: destinationURL, prettyPrint: prettyPrint)
                guard let self, !Task.isCancelled else { return }
                status = .succeeded(result)
                await budget.record(RequestEntry(
                    date: now(), link: link, statusCode: 200, savedFile: result.fileURL, byteCount: result.byteCount
                ))
            } catch is CancellationError {
                return
            } catch let error as URLError where error.code == .cancelled {
                return
            } catch {
                guard let self, !Task.isCancelled else { return }
                await handleFailure(error, link: link)
            }
        }
    }

    private func handleFailure(_ error: any Error, link: FigmaLink) async {
        status = .failed(userMessage(for: error))
        guard let figmaError = error as? FigmaError else { return }
        if case .rateLimited(let info) = figmaError, let seconds = info.retryAfter {
            budget.block(until: now().addingTimeInterval(TimeInterval(seconds)))
        }
        if figmaError.countsAgainstBudget {
            await budget.record(RequestEntry(date: now(), link: link, statusCode: figmaError.statusCode))
        }
    }
}
