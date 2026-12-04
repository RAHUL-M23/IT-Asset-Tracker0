import Foundation

enum IssueSeverity: String, CaseIterable, Identifiable, Codable {
    case low, medium, high, critical

    var id: String { rawValue }
    var title: String { rawValue.capitalized }
}

enum IssueStatus: String, CaseIterable, Identifiable, Codable {
    case open
    case inRepair
    case resolved

    var id: String { rawValue }

    var title: String {
        switch self {
        case .open: return "Open"
        case .inRepair: return "In Repair"
        case .resolved: return "Resolved"
        }
    }
}

/// A problem ("challenge") raised by a user against an asset.
struct IssueReport: Identifiable, Hashable {
    let id: UUID
    let assetID: UUID
    let userID: UUID
    var summary: String
    var severity: IssueSeverity
    var reportedAt: Date
    var status: IssueStatus
}
