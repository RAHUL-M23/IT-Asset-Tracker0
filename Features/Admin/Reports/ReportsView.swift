import SwiftUI

/// Expense & maintenance report with summary cards and CSV export.
struct ReportsView: View {
    @EnvironmentObject private var store: DataStore
    @StateObject private var viewModel = ReportsViewModel()

    var body: some View {
        NavigationStack {
            let rows = viewModel.rows(store: store)

            ScrollView {
                VStack(spacing: 14) {
                    summarySection

                    ShareLink(item: viewModel.csvFile(rows: rows),
                              preview: SharePreview("IT Asset Expense Report.csv",
                                                    image: Image(systemName: "tablecells"))) {
                        Label("Export / Share CSV", systemImage: "square.and.arrow.up")
                            .font(.headline)
                            .foregroundStyle(Color.black)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(Theme.emerald, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                    }
                    .disabled(rows.isEmpty)

                    SectionHeader(title: "Maintenance & Expense Details", systemImage: "list.bullet.rectangle")

                    if rows.isEmpty {
                        EmptyStateView(icon: "doc.text.magnifyingglass", title: "No maintenance records",
                                       message: "Repairs started from the Issues tab will appear here.")
                    } else {
                        ForEach(rows) { row in
                            rowCard(row)
                        }
                    }
                }
                .padding()
            }
            .background(AppBackground())
            .navigationTitle("Reports")
        }
    }

    private var summarySection: some View {
        VStack(spacing: 12) {
            SummaryCard(title: "Total Asset Value", value: Formatters.rupees(store.totalAssetValue),
                        icon: "indianrupeesign.circle.fill", tint: Theme.blue)
            HStack(spacing: 12) {
                SummaryCard(title: "Total Repair Spend", value: Formatters.rupees(store.totalRepairSpend),
                            icon: "wrench.and.screwdriver.fill", tint: Theme.amber)
                SummaryCard(title: "Active Repairs", value: "\(store.activeRepairCount)",
                            icon: "hammer.fill", tint: Theme.danger)
            }
        }
    }

    private func rowCard(_ row: ExpenseReportRow) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(row.assetName).font(.headline).lineLimit(1)
                    Text(row.assetTag).font(.caption).foregroundStyle(.secondary)
                }
                Spacer()
                Pill(text: row.isCompleted ? "Completed" : "In Progress",
                     color: row.isCompleted ? Theme.emerald : Theme.amber,
                     icon: row.isCompleted ? "checkmark.seal.fill" : "wrench.and.screwdriver.fill")
            }
            Divider()
            InfoRow(label: "Used By", value: row.usedBy)
            InfoRow(label: "Initial Purchase Price", value: Formatters.rupees(row.purchasePrice))
            InfoRow(label: "Repair / Maintenance", value: row.repairCost.map(Formatters.rupees) ?? "Pending")
            InfoRow(label: "Service Date & Time", value: Formatters.dateTime(row.serviceDate))
            InfoRow(label: "Technician", value: row.technician)
        }
        .glassCard()
    }
}
