import FigmaHelperCore
import SwiftUI

struct EstimateText: View {
    let estimate: BudgetEstimate

    var body: some View {
        switch estimate {
        case .nothingPlanned:
            Text("Enter how many requests you plan to make.")
        case .fitsNow(let leftAfter):
            Text("Fits right now, with ^[\(leftAfter) request](inflect: true) to spare.")
        case .spreadOverMinutes(let availableNow, let extraMinutes):
            Text("^[\(availableNow) request](inflect: true) now, the rest over ^[\(extraMinutes) more minute](inflect: true).")
        case .exceedsMonthlyBudget(let overflow, let extraMonths):
            Text("Over budget by ^[\(overflow) request](inflect: true): wait ^[\(extraMonths) more month](inflect: true) or use a Dev/Full seat on a paid plan.")
        }
    }
}
