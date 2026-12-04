import Foundation

final class ReportsViewModel: ObservableObject {

    /// Builds the report rows (one per maintenance job), newest service first.
    func rows(store: DataStore) -> [ExpenseReportRow] {
        store.maintenance
            .sorted { $0.serviceDate > $1.serviceDate }
            .compactMap { job in
                guard let asset = store.asset(id: job.assetID) else { return nil }
                return ExpenseReportRow(
                    id: job.id,
                    assetName: asset.name,
                    assetTag: asset.tag,
                    usedBy: store.user(id: job.usedByUserID)?.name ?? "—",
                    purchasePrice: asset.purchasePrice,
                    repairCost: job.repairCost,
                    serviceDate: job.serviceDate,
                    technician: job.technician,
                    isCompleted: !job.isActive
                )
            }
    }

    /// CSV payload for `ShareLink`.
    func csvFile(rows: [ExpenseReportRow]) -> CSVFile {
        CSVFile(text: CSVExporter.makeCSV(rows: rows), fileName: "IT_Asset_Expense_Report.csv")
    }
}
