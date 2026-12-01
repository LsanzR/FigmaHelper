import FigmaHelperCore
import Foundation

extension RateLimit {
    var title: LocalizedStringResource {
        switch window {
        case .minute: "\(count) requests per minute"
        case .month: "Up to \(count) requests per month"
        }
    }
}
