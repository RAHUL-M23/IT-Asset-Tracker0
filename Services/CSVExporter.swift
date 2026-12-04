import SwiftUI
import UniformTypeIdentifiers

/// Builds the CSV text for the expense & maintenance report.
enum CSVExporter {

    private static let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyy-MM-dd HH:mm"
        return formatter
    }()

    static func makeCSV(rows: [ExpenseReportRow]) -> String {
        let header = ["Asset Name", "Asset Tag", "Used By", "Initial Purchase Price (INR)",
                      "Repair/Maintenance Amount (INR)", "Service Date & Time", "Assigned Technician", "Status"]
        var lines = [header.map(escape).joined(separator: ",")]
        for row in rows {
            let fields = [
                row.assetName,
                row.assetTag,
                row.usedBy,
                String(format: "%.2f", row.purchasePrice),
                row.repairCost.map { String(format: "%.2f", $0) } ?? "Pending",
                dateFormatter.string(from: row.serviceDate),
                row.technician,
                row.isCompleted ? "Completed" : "In Progress"
            ]
            lines.append(fields.map(escape).joined(separator: ","))
        }
        return lines.joined(separator: "\n")
    }

    private static func escape(_ value: String) -> String {
        guard value.contains(",") || value.contains("\"") || value.contains("\n") else { return value }
        return "\"" + value.replacingOccurrences(of: "\"", with: "\"\"") + "\""
    }
}

/// A shareable CSV file (used with `ShareLink`).
struct CSVFile: Transferable {
    let text: String
    let fileName: String

    static var transferRepresentation: some TransferRepresentation {
        FileRepresentation(exportedContentType: .commaSeparatedText) { csv in
            let url = FileManager.default.temporaryDirectory.appendingPathComponent(csv.fileName)
            try csv.text.write(to: url, atomically: true, encoding: .utf8)
            return SentTransferredFile(url)
        }
    }
}
