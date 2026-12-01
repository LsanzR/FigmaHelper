import Foundation
import Testing
@testable import FigmaHelperCore

@Suite("Figma API request and response handling")
struct FigmaAPITests {
    private let link = FigmaLink(fileKey: "AbCdEfGh1234567890XyZq", nodeId: "454:2336")

    private func response(status: Int, headers: [String: String] = [:]) throws -> HTTPURLResponse {
        try #require(HTTPURLResponse(
            url: URL(filePath: "/"), statusCode: status, httpVersion: "HTTP/1.1", headerFields: headers
        ))
    }

    @Test func buildsNodesRequest() throws {
        let request = try FigmaAPI.nodesRequest(for: link, token: "secret")
        #expect(request.url?.absoluteString == "https://api.figma.com/v1/files/AbCdEfGh1234567890XyZq/nodes?ids=454:2336")
        #expect(request.value(forHTTPHeaderField: "X-Figma-Token") == "secret")
        #expect(request.httpMethod == "GET")
    }

    @Test("2xx responses are not errors", arguments: [200, 204])
    func successIsNotAnError(status: Int) throws {
        #expect(FigmaAPI.error(for: try response(status: status), body: nil) == nil)
    }

    @Test func httpErrorUsesFigmaMessage() throws {
        let body = Data(#"{"status":403,"err":"Invalid token"}"#.utf8)
        let error = FigmaAPI.error(for: try response(status: 403), body: body)
        #expect(error == .http(status: 403, message: "Invalid token"))
    }

    @Test func rateLimitReadsHeaders() throws {
        let headers = [
            "Retry-After": "120",
            "X-Figma-Plan-Tier": "pro",
            "X-Figma-Rate-Limit-Type": "low",
            "X-Figma-Upgrade-Link": "https://www.figma.com/pricing",
        ]
        let error = try #require(FigmaAPI.error(for: try response(status: 429, headers: headers), body: nil))
        guard case .rateLimited(let info) = error else {
            Issue.record("Expected .rateLimited, got \(error)")
            return
        }
        #expect(info.retryAfter == 120)
        #expect(info.planTier == "pro")
        #expect(info.seat == .viewCollab)
        #expect(info.upgradeLink?.host() == "www.figma.com")
    }

    @Test("Error message extraction", arguments: [
        (#"{"status":404,"err":"Not found"}"#, "Not found"),
        (#"{"message":"Bad request"}"#, "Bad request"),
        ("plain text failure", "plain text failure"),
    ])
    func errorMessage(body: String, expected: String) {
        #expect(FigmaAPI.errorMessage(from: Data(body.utf8)) == expected)
    }

    @Test("Only requests that reached Figma count against the budget", arguments: [
        (FigmaError.http(status: 404, message: ""), true),
        (.invalidJSON, true),
        (.rateLimited(RateLimitInfo()), false),
        (.invalidRequest, false),
        (.invalidResponse, false),
    ])
    func countsAgainstBudget(error: FigmaError, expected: Bool) {
        #expect(error.countsAgainstBudget == expected)
    }
}
