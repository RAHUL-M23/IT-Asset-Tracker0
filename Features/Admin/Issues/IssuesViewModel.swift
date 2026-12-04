import Foundation

enum IssueFilter: String, CaseIterable, Identifiable {
    case all = "All"
    case open = "Open"
    case inRepair = "In Repair"
    case resolved = "Resolved"

    var id: String { rawValue }

    func matches(_ status: IssueStatus) -> Bool {
        switch self {
        case .all: return true
        case .open: return status == .open
        case .inRepair: return status == .inRepair
        case .resolved: return status == .resolved
        }
    }
}

final class IssuesViewModel: ObservableObject {
    @Published var filter: IssueFilter = .open
    @Published var startTarget: IssueReport?
    @Published var completeTarget: IssueReport?

    func filteredIssues(_ issues: [IssueReport]) -> [IssueReport] {
        issues
            .filter { filter.matches($0.status) }
            .sorted { $0.reportedAt > $1.reportedAt }
    }
}
