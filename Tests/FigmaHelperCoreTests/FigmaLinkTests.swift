import Testing
@testable import FigmaHelperCore

@Suite("Figma link parsing")
struct FigmaLinkTests {
    @Test("Valid links produce the file key and API node id", arguments: [
        ("https://www.figma.com/design/AbCdEfGh1234567890XyZq/My-App?node-id=454-2336&t=abc-0",
         "AbCdEfGh1234567890XyZq", "454:2336"),
        ("https://www.figma.com/file/AbCdEfGh1234567890XyZq/My-App?type=design&node-id=454%3A2336",
         "AbCdEfGh1234567890XyZq", "454:2336"),
        ("https://figma.com/proto/KEY123/Flow?node-id=1-2", "KEY123", "1:2"),
        ("  https://www.figma.com/board/KEY/Board?node-id=9-9  \n", "KEY", "9:9"),
        ("https://www.figma.com/design/MAINKEY/branch/BRANCHKEY/App?node-id=1-2", "BRANCHKEY", "1:2"),
    ])
    func parsesValidLinks(url: String, fileKey: String, nodeId: String) throws {
        let link = try FigmaLink.parse(url)
        #expect(link.fileKey == fileKey)
        #expect(link.nodeId == nodeId)
    }

    @Test("Invalid input reports a specific error", arguments: [
        ("", FigmaLinkError.notAURL),
        ("not a link", .notAURL),
        ("https://google.com/design/KEY/App?node-id=1-2", .notFigma),
        ("https://evilfigma.com/design/KEY/App?node-id=1-2", .notFigma),
        ("https://www.figma.com/community/plugin/123", .missingFileKey),
        ("https://www.figma.com/design/KEY/App", .missingNodeId),
        ("https://www.figma.com/design/KEY/App?node-id=", .missingNodeId),
    ])
    func rejectsInvalidLinks(url: String, expected: FigmaLinkError) {
        #expect(throws: expected) {
            try FigmaLink.parse(url)
        }
    }

    @Test("Suggested file name uses the URL slug, falling back to the file key", arguments: [
        (FigmaLink(fileKey: "KEY", nodeId: "454:2336", fileSlug: "My-App"), "My-App_454-2336.json"),
        (FigmaLink(fileKey: "KEY", nodeId: "454:2336", fileSlug: nil), "KEY_454-2336.json"),
        (FigmaLink(fileKey: "KEY", nodeId: "454:2336", fileSlug: ""), "KEY_454-2336.json"),
        (FigmaLink(fileKey: "KEY", nodeId: "I1:2;3:4", fileSlug: "App"), "App_I1-2_3-4.json"),
    ])
    func suggestedFileName(link: FigmaLink, expected: String) {
        #expect(link.suggestedFileName == expected)
    }
}
