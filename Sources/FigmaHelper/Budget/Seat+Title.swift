import FigmaHelperCore
import Foundation

extension Seat {
    var title: LocalizedStringResource {
        switch self {
        case .viewCollab: "View / Collab"
        case .devFull: "Dev / Full"
        }
    }
}
