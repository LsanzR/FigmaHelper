import FigmaHelperCore
import SwiftUI

/// Plan and seat picker, live usage, and the "how many requests can I make" calculator.
struct BudgetSection: View {
    @Environment(BudgetViewModel.self) private var viewModel

    var body: some View {
        @Bindable var viewModel = viewModel

        Section {
            Picker("Plan", selection: $viewModel.plan) {
                ForEach(Plan.allCases) { plan in
                    Text(plan.title).tag(plan)
                }
            }
            Picker("Seat", selection: $viewModel.seat) {
                ForEach(Seat.allCases) { seat in
                    Text(seat.title).tag(seat)
                }
            }
            .pickerStyle(.segmented)
            LabeledContent("Limit") {
                Text(viewModel.limit.title)
            }
            UsageMeter()
            PlannedRequestsRow()
            LabeledContent {
                Button("Reset Counter", action: viewModel.resetUsage)
            } label: {
                Text("Counted locally")
                Text("Only requests made with this app are counted.")
            }
            if let errorMessage = viewModel.errorMessage {
                Label(errorMessage, systemImage: "externaldrive.badge.exclamationmark")
                    .foregroundStyle(.orange)
            }
        } header: {
            Text("Rate-Limit Budget")
        } footer: {
            Text(viewModel.isStarterWithDevSeat
                 ? "Starter plans have no Dev/Full seats, so the View/Collab limit applies."
                 : "Tier 1 endpoints: GET file, GET file nodes, GET image.")
                .foregroundStyle(.secondary)
        }
    }
}
