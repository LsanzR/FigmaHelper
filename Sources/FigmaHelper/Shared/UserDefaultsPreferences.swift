import FigmaHelperCore
import Foundation

final class UserDefaultsPreferences: PreferencesStoring {
    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    var outputDirectory: URL? {
        get { defaults.string(forKey: Key.outputDirectory).map { URL(filePath: $0, directoryHint: .isDirectory) } }
        set { defaults.set(newValue?.path(percentEncoded: false), forKey: Key.outputDirectory) }
    }

    var prettyPrint: Bool {
        get { defaults.bool(forKey: Key.prettyPrint) }
        set { defaults.set(newValue, forKey: Key.prettyPrint) }
    }

    var plan: Plan? {
        get { defaults.string(forKey: Key.plan).flatMap(Plan.init(rawValue:)) }
        set { defaults.set(newValue?.rawValue, forKey: Key.plan) }
    }

    var seat: Seat? {
        get { defaults.string(forKey: Key.seat).flatMap(Seat.init(rawValue:)) }
        set { defaults.set(newValue?.rawValue, forKey: Key.seat) }
    }

    private enum Key {
        static let outputDirectory = "outputDirectory"
        static let prettyPrint = "prettyPrint"
        static let plan = "plan"
        static let seat = "seat"
    }
}
