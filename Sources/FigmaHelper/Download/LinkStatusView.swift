import FigmaHelperCore
import SwiftUI

/// Shows what was parsed from the link, or why it couldn't be.
struct LinkStatusView: View {
    let link: FigmaLink?
    let errorMessage: String?

    var body: some View {
        if let link {
            LabeledContent("File key") {
                Text(verbatim: link.fileKey)
                    .monospaced()
                    .textSelection(.enabled)
            }
            LabeledContent("Node id") {
                Text(verbatim: link.nodeId)
                    .monospaced()
                    .textSelection(.enabled)
            }
        } else if let errorMessage {
            Label(errorMessage, systemImage: "exclamationmark.triangle.fill")
                .foregroundStyle(.orange)
        }
    }
}
