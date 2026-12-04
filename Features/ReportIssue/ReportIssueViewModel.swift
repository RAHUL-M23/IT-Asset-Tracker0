import Foundation

final class ReportIssueViewModel: ObservableObject {
    @Published var issueDescription = ""
    @Published var severity: IssueSeverity = .medium
    @Published var didAttempt = false
    @Published var errorMessage: String?

    /// Shown in the form; the real timestamp is captured at submission.
    let openedAt = Date()

    var descriptionError: String? {
        didAttempt ? Validators.requiredError(issueDescription, field: "Description", minLength: 10) : nil
    }

    /// Submits the report; returns `true` when it was saved.
    func submit(assetID: UUID, userID: UUID, store: DataStore) -> Bool {
        didAttempt = true
        guard Validators.requiredError(issueDescription, field: "Description", minLength: 10) == nil else { return false }
        do {
            try store.reportIssue(assetID: assetID, userID: userID,
                                  summary: issueDescription.trimmingCharacters(in: .whitespacesAndNewlines),
                                  severity: severity)
            return true
        } catch {
            errorMessage = error.localizedDescription
            return false
        }
    }
}
