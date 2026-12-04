import Foundation

/// State for the "Start Repair" form.
final class StartRepairViewModel: ObservableObject {
    @Published var selectedTechnician = AppConstants.technicians[0]
    @Published var customTechnician = ""
    @Published var serviceDate = Date()
    @Published var didAttempt = false
    @Published var errorMessage: String?

    var isCustom: Bool { selectedTechnician == AppConstants.otherTechnicianOption }

    var technicianName: String {
        isCustom ? customTechnician.trimmingCharacters(in: .whitespacesAndNewlines) : selectedTechnician
    }

    var technicianError: String? {
        guard didAttempt, isCustom else { return nil }
        return Validators.requiredError(customTechnician, field: "Technician name", minLength: 2)
    }

    func submit(issue: IssueReport, store: DataStore) -> Bool {
        didAttempt = true
        errorMessage = nil
        if isCustom, Validators.requiredError(customTechnician, field: "Technician name", minLength: 2) != nil {
            return false
        }
        do {
            try store.startRepair(issueID: issue.id, technician: technicianName, serviceDate: serviceDate)
            return true
        } catch {
            errorMessage = error.localizedDescription
            return false
        }
    }
}

/// State for the "Complete Repair" form.
final class CompleteRepairViewModel: ObservableObject {
    @Published var costText = ""
    @Published var notes = ""
    @Published var didAttempt = false
    @Published var errorMessage: String?

    var costError: String? {
        didAttempt ? Validators.amountError(costText, field: "Repair cost", allowZero: true) : nil
    }

    var notesError: String? {
        didAttempt ? Validators.requiredError(notes, field: "Resolution notes", minLength: 5) : nil
    }

    func submit(issue: IssueReport, store: DataStore) -> Bool {
        didAttempt = true
        errorMessage = nil
        guard Validators.amountError(costText, field: "Repair cost", allowZero: true) == nil,
              Validators.requiredError(notes, field: "Resolution notes", minLength: 5) == nil,
              let cost = Validators.parseAmount(costText) else {
            return false
        }
        do {
            try store.completeRepair(issueID: issue.id, cost: cost,
                                     notes: notes.trimmingCharacters(in: .whitespacesAndNewlines))
            return true
        } catch {
            errorMessage = error.localizedDescription
            return false
        }
    }
}
