import FigmaHelperCore
import Foundation
import Testing
@testable import FigmaHelper

@Suite("Download ViewModel")
struct DownloadViewModelTests {
    private static let validLink = "https://www.figma.com/design/KEY/My-App?node-id=454-2336"
    private let now = Date(timeIntervalSince1970: 1_800_000_000)
    private let fileSystem = StubFileSystem()
    private let history = InMemoryHistory()

    private func makeSUT(
        _ behavior: StubDownloader.Behavior = .succeed(byteCount: 42),
        token: String? = "token",
        plan: Plan = .professional,
        seat: Seat = .viewCollab
    ) async -> (DownloadViewModel, BudgetStore) {
        let preferences = InMemoryPreferences(plan: plan, seat: seat)
        let now = now
        let budget = BudgetStore(history: history, preferences: preferences, now: { now })
        await budget.load()
        let sut = DownloadViewModel(
            downloader: StubDownloader(behavior: behavior),
            fileSystem: fileSystem,
            preferences: preferences,
            tokenSession: TokenSession(store: StubTokenStore(token: token), environment: [:]),
            budget: budget,
            now: { now }
        )
        sut.linkText = Self.validLink
        return (sut, budget)
    }

    // MARK: Derived state

    @Test func derivesDestinationFromLinkWhenNoNameTyped() async {
        let (sut, _) = await makeSUT()
        #expect(sut.destinationURL?.lastPathComponent == "My-App_454-2336.json")
        sut.fileName = "custom"
        #expect(sut.destinationURL?.lastPathComponent == "custom.json")
    }

    @Test func cannotDownloadWithoutToken() async {
        let (sut, _) = await makeSUT(token: nil)
        #expect(!sut.canDownload)
    }

    @Test func invalidLinkShowsMappedMessage() async {
        let (sut, _) = await makeSUT()
        sut.linkText = "https://www.figma.com/design/KEY/App"
        #expect(!sut.canDownload)
        #expect(sut.linkErrorMessage?.contains("node-id") == true)
    }

    // MARK: Download intent

    @Test func successSavesStatusAndRecordsHistory() async throws {
        let (sut, budget) = await makeSUT()
        sut.download()
        await sut.downloadTask?.value

        guard case .succeeded(let result) = sut.status else {
            Issue.record("Expected success, got \(sut.status)")
            return
        }
        #expect(result.byteCount == 42)
        let stored = try #require(await history.entries.first)
        #expect(stored.statusCode == 200)
        #expect(stored.link?.nodeId == "454:2336")
        #expect(budget.snapshot(at: now).used == 1)
    }

    @Test func httpFailureCountsAgainstBudgetWithMappedMessage() async {
        let (sut, budget) = await makeSUT(.fail(.http(status: 404, message: "Not found")))
        sut.download()
        await sut.downloadTask?.value

        guard case .failed(let message) = sut.status else {
            Issue.record("Expected failure, got \(sut.status)")
            return
        }
        #expect(message.contains("404"))
        #expect(await history.entries.first?.statusCode == 404)
        #expect(budget.snapshot(at: now).used == 1)
    }

    @Test func rateLimitBlocksWithoutCounting() async {
        let (sut, budget) = await makeSUT(.fail(.rateLimited(RateLimitInfo(retryAfter: 30))))
        sut.download()
        await sut.downloadTask?.value

        #expect(budget.blockedUntil == now.addingTimeInterval(30))
        #expect(await history.entries.isEmpty)

        // A second attempt is refused locally until Retry-After passes.
        sut.download()
        #expect(sut.downloadTask == nil || sut.status != .running)
        guard case .failed = sut.status else {
            Issue.record("Expected the back-off message")
            return
        }
    }

    @Test func cancellationLeavesNoTrace() async {
        let (sut, budget) = await makeSUT(.waitForCancellation)
        sut.download()
        #expect(sut.status == .running)
        let task = sut.downloadTask

        sut.cancel()
        await task?.value

        #expect(sut.status == .idle)
        #expect(await history.entries.isEmpty)
        #expect(budget.snapshot(at: now).used == 0)
    }

    // MARK: Confirmations

    @Test func exhaustedBudgetAsksForConfirmation() async {
        let entries = (0..<20).map { RequestEntry(date: now.addingTimeInterval(TimeInterval(-$0 - 1)), link: nil, statusCode: 200) }
        try? await history.add(contentsOf: entries)
        let (sut, _) = await makeSUT()

        sut.download()

        #expect(sut.pendingConfirmation == .overBudget(RateLimit(count: 20, window: .month)))
        #expect(sut.downloadTask == nil)
    }

    @Test func existingFileAsksBeforeOverwritingThenDownloads() async throws {
        let (sut, _) = await makeSUT()
        let destination = try #require(sut.destinationURL)
        fileSystem.existingFiles = [destination]

        sut.download()
        #expect(sut.pendingConfirmation == .overwrite(fileName: "My-App_454-2336.json"))

        sut.confirm(.overwrite(fileName: "My-App_454-2336.json"))
        await sut.downloadTask?.value
        guard case .succeeded = sut.status else {
            Issue.record("Expected success after confirming")
            return
        }
    }

    // MARK: History actions

    @Test func reuseRebuildsAParsableLink() async throws {
        let (sut, _) = await makeSUT()
        sut.linkText = ""
        let entry = RequestEntry(date: now, link: FigmaLink(fileKey: "ABC", nodeId: "1:2", fileSlug: "Flow"), statusCode: 200)

        sut.reuse(entry)

        let link = try #require(sut.link)
        #expect(link.fileKey == "ABC")
        #expect(link.nodeId == "1:2")
    }

    @Test func revealOnlyOpensExistingFiles() async {
        let (sut, _) = await makeSUT()
        let file = URL(filePath: "/tmp/figma/a.json")
        let entry = RequestEntry(date: now, link: nil, statusCode: 200, savedFile: file)

        sut.reveal(entry)
        #expect(fileSystem.revealed.isEmpty)

        fileSystem.existingFiles = [file]
        sut.reveal(entry)
        #expect(fileSystem.revealed == [file])
    }
}
