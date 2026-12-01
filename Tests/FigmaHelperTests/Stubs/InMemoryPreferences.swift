import FigmaHelperCore
import Foundation
@testable import FigmaHelper

final class InMemoryPreferences: PreferencesStoring {
    var outputDirectory: URL?
    var prettyPrint = false
    var plan: Plan?
    var seat: Seat?

    init(outputDirectory: URL? = URL(filePath: "/tmp/figma", directoryHint: .isDirectory), plan: Plan? = nil, seat: Seat? = nil) {
        self.outputDirectory = outputDirectory
        self.plan = plan
        self.seat = seat
    }
}
