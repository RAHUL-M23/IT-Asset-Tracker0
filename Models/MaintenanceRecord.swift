import Foundation

/// A repair / service job handled by a technician.
struct MaintenanceRecord: Identifiable, Hashable {
    let id: UUID
    let assetID: UUID
    var issueID: UUID?
    /// The user who was using (or reported) the asset when it went for repair.
    var usedByUserID: UUID?
    var technician: String
    var serviceDate: Date
    var repairCost: Double?
    var resolutionNotes: String
    var completedDate: Date?

    var isActive: Bool { completedDate == nil }
}
