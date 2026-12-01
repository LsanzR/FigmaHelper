import FigmaHelperCore
import SwiftUI

/// A question the user must answer before the download starts.
enum PendingConfirmation: Equatable {
    case overBudget(RateLimit)
    case overwrite(fileName: String)

    var title: LocalizedStringResource {
        switch self {
        case .overBudget: "Over your Figma budget"
        case .overwrite: "Replace existing file?"
        }
    }

    var message: LocalizedStringResource {
        switch self {
        case .overBudget(let limit):
            switch limit.window {
            case .minute: "You've used all \(limit.count) requests for this minute. Figma will probably answer 429."
            case .month: "You've used all \(limit.count) requests for this month. Figma will probably answer 429."
            }
        case .overwrite(let fileName):
            "\(fileName) already exists in this folder."
        }
    }

    var confirmLabel: LocalizedStringResource {
        switch self {
        case .overBudget: "Send Anyway"
        case .overwrite: "Replace"
        }
    }
}
