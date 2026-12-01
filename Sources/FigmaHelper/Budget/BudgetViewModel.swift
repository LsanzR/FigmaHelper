import FigmaHelperCore
import Foundation
import Observation

/// Budget feature: plan/seat selection, live usage and the planned-requests calculator.
@Observable
final class BudgetViewModel {
    var plannedRequests = 1

    @ObservationIgnored private var resetTask: Task<Void, Never>?
    private let store: BudgetStore

    init(store: BudgetStore) {
        self.store = store
    }

    var plan: Plan {
        get { store.plan }
        set { store.plan = newValue }
    }

    var seat: Seat {
        get { store.seat }
        set { store.seat = newValue }
    }

    var limit: RateLimit { store.limit }
    var blockedUntil: Date? { store.blockedUntil }
    var errorMessage: String? { store.errorMessage }
    var isStarterWithDevSeat: Bool { plan == .starter && seat == .devFull }

    func snapshot(at date: Date) -> UsageSnapshot {
        store.snapshot(at: date)
    }

    var estimate: BudgetEstimate {
        BudgetEstimate(planned: plannedRequests, limit: limit, remaining: snapshot(at: .now).remaining)
    }

    /// Moments the display changes on its own, so the view refreshes only then.
    var refreshDates: [Date] {
        [snapshot(at: .now).nextChange, blockedUntil].compactMap(\.self).sorted()
    }

    func resetUsage() {
        resetTask?.cancel()
        resetTask = Task { [store] in
            await store.reset()
        }
    }
}
