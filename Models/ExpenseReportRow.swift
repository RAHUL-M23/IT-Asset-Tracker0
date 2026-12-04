import Foundation

/// A flattened row used by the expense & maintenance report and CSV export.
struct ExpenseReportRow: Identifiable, Hashable {
    let id: UUID
    let assetName: String
    let assetTag: String
    let usedBy: String
    let purchasePrice: Double
    let repairCost: Double?
    let serviceDate: Date
    let technician: String
    let isCompleted: Bool
}
