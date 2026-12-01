import FigmaHelperCore
import Foundation

extension Plan {
    var title: LocalizedStringResource {
        switch self {
        case .starter: "Starter"
        case .professional: "Professional"
        case .organization: "Organization"
        case .enterprise: "Enterprise"
        }
    }
}
