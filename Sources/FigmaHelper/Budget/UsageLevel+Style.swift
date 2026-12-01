import FigmaHelperCore
import SwiftUI

extension UsageLevel {
    var tint: Color {
        switch self {
        case .available: .green
        case .high: .orange
        case .exhausted: .red
        }
    }

    /// Paired with the tint so the state is readable without color.
    var symbol: String {
        switch self {
        case .available: "checkmark.circle.fill"
        case .high: "exclamationmark.circle.fill"
        case .exhausted: "exclamationmark.octagon.fill"
        }
    }
}
