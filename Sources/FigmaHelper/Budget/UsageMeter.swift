import FigmaHelperCore
import SwiftUI

/// Gauge of requests used in the current window. Redraws only when a request ages out of the window
/// or Figma's Retry-After expires, instead of ticking every second.
struct UsageMeter: View {
    @Environment(BudgetViewModel.self) private var viewModel

    var body: some View {
        TimelineView(.explicit(viewModel.refreshDates)) { context in
            let snapshot = viewModel.snapshot(at: context.date)

            VStack(alignment: .leading, spacing: Metrics.spacingS) {
                Gauge(value: Double(min(snapshot.used, snapshot.limit.count)), in: 0...Double(snapshot.limit.count)) {
                    Text(snapshot.limit.window == .minute ? "Used this minute" : "Used this month")
                } currentValueLabel: {
                    Text("\(snapshot.used) of \(snapshot.limit.count)")
                        .monospacedDigit()
                }
                .tint(snapshot.level.tint)
                .accessibilityValue(Text("\(snapshot.used) of \(snapshot.limit.count) requests used"))

                UsageStatusLine(snapshot: snapshot, blockedUntil: viewModel.blockedUntil, now: context.date)
            }
        }
    }
}
