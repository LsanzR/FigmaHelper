import Foundation

/// Request building and response interpretation for `GET /v1/files/:key/nodes`.
/// Pure functions, so they can be tested without the network.
public enum FigmaAPI {
    /// Equivalent of `curl -H "X-Figma-Token: $FIGMA_TOKEN" "https://api.figma.com/v1/files/<KEY>/nodes?ids=<NODE>"`.
    public static func nodesRequest(for link: FigmaLink, token: String) throws(FigmaError) -> URLRequest {
        var components = URLComponents()
        components.scheme = "https"
        components.host = "api.figma.com"
        components.path = "/v1/files/\(link.fileKey)/nodes"
        components.queryItems = [URLQueryItem(name: "ids", value: link.nodeId)]
        guard let url = components.url else { throw .invalidRequest }

        var request = URLRequest(url: url, timeoutInterval: 120)
        request.setValue(token, forHTTPHeaderField: "X-Figma-Token")
        return request
    }

    /// Returns the error for a non-2xx response, or nil when the request succeeded.
    public static func error(for response: HTTPURLResponse, body: Data?) -> FigmaError? {
        switch response.statusCode {
        case 200..<300:
            nil
        case 429:
            .rateLimited(rateLimitInfo(from: response))
        default:
            .http(status: response.statusCode, message: body.map(errorMessage(from:)) ?? "")
        }
    }

    public static func rateLimitInfo(from response: HTTPURLResponse) -> RateLimitInfo {
        RateLimitInfo(
            retryAfter: response.value(forHTTPHeaderField: "Retry-After").flatMap { Int($0) },
            planTier: response.value(forHTTPHeaderField: "X-Figma-Plan-Tier"),
            limitType: response.value(forHTTPHeaderField: "X-Figma-Rate-Limit-Type"),
            upgradeLink: response.value(forHTTPHeaderField: "X-Figma-Upgrade-Link").flatMap(URL.init(string:))
        )
    }

    /// Figma error bodies look like `{"status":403,"err":"Invalid token"}`.
    public static func errorMessage(from data: Data) -> String {
        if let object = try? JSONSerialization.jsonObject(with: data) as? [String: Any] {
            if let message = object["err"] as? String { return message }
            if let message = object["message"] as? String { return message }
        }
        return String(decoding: data.prefix(300), as: UTF8.self)
    }
}
