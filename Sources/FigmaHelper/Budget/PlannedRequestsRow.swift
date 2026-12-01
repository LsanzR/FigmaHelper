import SwiftUI

/// "If I make N requests, what happens?"
struct PlannedRequestsRow: View {
    @Environment(BudgetViewModel.self) private var viewModel

    var body: some View {
        @Bindable var viewModel = viewModel

        LabeledContent {
            HStack(spacing: Metrics.spacingXS) {
                TextField("Planned requests", value: $viewModel.plannedRequests, format: .number)
                    .labelsHidden()
                    .multilineTextAlignment(.trailing)
                    .monospacedDigit()
                    .frame(width: Metrics.numberFieldWidth)
                Stepper("Planned requests", value: $viewModel.plannedRequests, in: 0...10_000)
                    .labelsHidden()
            }
        } label: {
            Text("Planned requests")
            EstimateText(estimate: viewModel.estimate)
        }
    }
}
