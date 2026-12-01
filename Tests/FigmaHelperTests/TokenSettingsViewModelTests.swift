import FigmaHelperCore
import Testing
@testable import FigmaHelper

@Suite("Token settings")
struct TokenSettingsViewModelTests {
    @Test func environmentTokenIsUsedUntilOneIsSaved() {
        let session = TokenSession(store: StubTokenStore(), environment: ["FIGMA_TOKEN": "from-env"])
        let sut = TokenSettingsViewModel(session: session)
        #expect(sut.draft == "from-env")
        #expect(session.activeToken == "from-env")
        #expect(!sut.isSaved)
    }

    @Test func saveTrimsAndStores() {
        let session = TokenSession(store: StubTokenStore(), environment: [:])
        let sut = TokenSettingsViewModel(session: session)
        sut.draft = "  abc  \n"

        sut.save()

        #expect(sut.isSaved)
        #expect(session.activeToken == "abc")
        #expect(sut.errorMessage == nil)
    }

    @Test func refusedWriteShowsAnError() {
        let session = TokenSession(store: StubTokenStore(refusesWrites: true), environment: [:])
        let sut = TokenSettingsViewModel(session: session)
        sut.draft = "abc"

        sut.save()

        #expect(!sut.isSaved)
        #expect(sut.errorMessage != nil)
    }

    @Test func removeClearsEverything() {
        let session = TokenSession(store: StubTokenStore(token: "abc"), environment: [:])
        let sut = TokenSettingsViewModel(session: session)

        sut.remove()

        #expect(session.activeToken == nil)
        #expect(sut.draft.isEmpty)
        #expect(!sut.hasSavedToken)
    }
}
