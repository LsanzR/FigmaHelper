import FigmaHelperCore
import Foundation

/// Maps errors to user-facing text at the presentation boundary, so raw `localizedDescription`
/// values from system frameworks never reach the UI.
func userMessage(for error: any Error) -> String {
    switch error {
    case let error as FigmaLinkError:
        message(for: error)
    case let error as FigmaError:
        message(for: error)
    case is PersistenceError:
        String(localized: "Couldn't open the download history. Usage is counted for this session only.")
    case let error as URLError where error.code == .notConnectedToInternet:
        String(localized: "You're offline. Check your connection and try again.")
    case let error as URLError where error.code == .timedOut:
        String(localized: "Figma took too long to answer. Try again.")
    case let error as CocoaError where error.code == .fileWriteNoPermission:
        String(localized: "No permission to write in that folder. Choose another one.")
    case let error as CocoaError where error.code == .fileWriteOutOfSpace:
        String(localized: "The disk is full.")
    default:
        String(localized: "Something went wrong. Please try again.")
    }
}

private func message(for error: FigmaLinkError) -> String {
    switch error {
    case .notAURL:
        String(localized: "Paste a Figma link (right click → Copy link to selection).")
    case .notFigma:
        String(localized: "That link isn't a figma.com URL.")
    case .missingFileKey:
        String(localized: "Couldn't find the file key in the link.")
    case .missingNodeId:
        String(localized: "The link has no node-id. Right click the section or frame → Copy link to selection.")
    }
}

private func message(for error: FigmaError) -> String {
    switch error {
    case .invalidRequest:
        return String(localized: "Couldn't build a request from this link.")
    case .invalidResponse:
        return String(localized: "Figma sent an unexpected response.")
    case .invalidJSON:
        return String(localized: "Figma's response wasn't valid JSON.")
    case .http(403, let detail):
        return String(localized: "Figma rejected the token (403: \(detail)). Check it hasn't expired and has the file_content:read scope.")
    case .http(404, _):
        return String(localized: "File or node not found (404). Check the link and that your account can open the file.")
    case .http(let status, let detail):
        return String(localized: "Figma returned \(status): \(detail)")
    case .rateLimited(let info):
        var parts = [String(localized: "Rate limited by Figma (429).")]
        if let wait = info.retryAfterDescription {
            parts.append(String(localized: "Retry after \(wait)."))
        }
        if let seat = info.seat {
            parts.append(String(localized: "Seat limit: \(seat.rawValue)."))
        }
        if let tier = info.planTier {
            parts.append(String(localized: "Plan tier: \(tier)."))
        }
        return parts.joined(separator: " ")
    }
}
