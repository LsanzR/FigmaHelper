import FigmaHelperCore
import Foundation

/// Small user preferences. Kept in UserDefaults: four scalar values don't warrant a database.
protocol PreferencesStoring: AnyObject {
    var outputDirectory: URL? { get set }
    var prettyPrint: Bool { get set }
    var plan: Plan? { get set }
    var seat: Seat? { get set }
}
