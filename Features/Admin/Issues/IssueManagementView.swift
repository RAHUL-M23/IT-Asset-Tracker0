import SwiftUI

/// Admin queue of user-reported issues with the maintenance workflow.
struct IssueManagementView: View {
    @EnvironmentObject private var store: DataStore
    @StateObject private var viewModel = IssuesViewModel()

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 12) {
                    Picker("Filter", selection: $viewModel.filter) {
                        ForEach(IssueFilter.allCases) { item in
                            Text(item.rawValue).tag(item)
                        }
                    }
                    .pickerStyle(.segmented)

                    let items = viewModel.filteredIssues(store.issues)
                    if items.isEmpty {
                        EmptyStateView(icon: "checkmark.shield", title: "Nothing here",
                                       message: "No issues match this filter.")
                    } else {
                        ForEach(items) { issue in
                            issueCard(issue)
                        }
                    }
                }
                .padding()
            }
            .background(AppBackground())
            .navigationTitle("Issues & Maintenance")
            .sheet(item: $viewModel.startTarget) { issue in
                StartRepairView(issue: issue)
            }
            .sheet(item: $viewModel.completeTarget) { issue in
                CompleteRepairView(issue: issue)
            }
        }
    }

    private func issueCard(_ issue: IssueReport) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text(store.assetName(id: issue.assetID)).font(.headline).lineLimit(1)
                Spacer()
                IssueStatusBadge(status: issue.status)
            }

            Text(issue.summary).font(.subheadline)

            HStack {
                SeverityBadge(severity: issue.severity)
                Spacer()
                Label(store.userName(id: issue.userID), systemImage: "person.fill")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Text("Reported \(Formatters.dateTime(issue.reportedAt))")
                .font(.caption)
                .foregroundStyle(.secondary)

            if let job = store.maintenanceRecord(forIssue: issue), issue.status != .open {
                Divider()
                VStack(alignment: .leading, spacing: 6) {
                    InfoRow(label: "Technician", value: job.technician)
                    InfoRow(label: "Service Date", value: Formatters.dateTime(job.serviceDate))
                    if let cost = job.repairCost {
                        InfoRow(label: "Repair Cost", value: Formatters.rupees(cost))
                    }
                    if !job.resolutionNotes.isEmpty {
                        InfoRow(label: "Resolution", value: job.resolutionNotes)
                    }
                }
            }

            switch issue.status {
            case .open:
                Button {
                    viewModel.startTarget = issue
                } label: {
                    Label("Start Repair & Assign Technician", systemImage: "wrench.and.screwdriver.fill")
                }
                .buttonStyle(PrimaryButtonStyle(tint: Theme.amber))
            case .inRepair:
                Button {
                    viewModel.completeTarget = issue
                } label: {
                    Label("Complete Repair", systemImage: "checkmark.seal.fill")
                }
                .buttonStyle(PrimaryButtonStyle())
            case .resolved:
                EmptyView()
            }
        }
        .glassCard()
    }
}
