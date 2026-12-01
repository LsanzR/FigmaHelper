import FigmaHelperCore
import SwiftUI

/// The budget state in words plus an icon, so it never relies on the gauge color alone.
struct UsageStatusLine: View {
    let snapshot: UsageSnapshot
    let blockedUntil: Date?
    let now: Date

    var body: some View {
        if let blockedUntil, blockedUntil > now {
            Label {
                Text("Figma returned 429. Retry in \(Text(blockedUntil, style: .timer)).")
            } icon: {
                Image(systemName: "hourglass")
            }
            .foregroundStyle(.red)
        } else if let next = snapshot.nextAvailable {
            Label {
                switch snapshot.limit.window {
                case .minute:
                    Text("Limit reached. Next request in \(Text(next, style: .timer)).")
                case .month:
                    Text("Limit reached. Resets \(next, format: .dateTime.day().month().year()).")
                }
            } icon: {
                Image(systemName: snapshot.level.symbol)
            }
            .foregroundStyle(snapshot.level.tint)
        } else {
            Label {
                switch snapshot.limit.window {
                case .minute: Text("\(snapshot.remaining) left this minute")
                case .month: Text("\(snapshot.remaining) left this month")
                }
            } icon: {
                Image(systemName: snapshot.level.symbol)
                    .foregroundStyle(snapshot.level.tint)
            }
            .foregroundStyle(.secondary)
        }
    }
}
