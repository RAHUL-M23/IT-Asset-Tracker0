import SwiftUI

// UI-specific styling for model enums (kept out of the Models folder on purpose).

extension AssetStatus {
    var color: Color {
        switch self {
        case .available: return Theme.emerald
        case .inUse: return Theme.blue
        case .underRepair: return Theme.amber
        }
    }

    var icon: String {
        switch self {
        case .available: return "checkmark.circle.fill"
        case .inUse: return "person.fill.checkmark"
        case .underRepair: return "wrench.and.screwdriver.fill"
        }
    }
}

extension IssueSeverity {
    var color: Color {
        switch self {
        case .low: return Theme.emerald
        case .medium: return Theme.blue
        case .high: return Theme.amber
        case .critical: return Theme.danger
        }
    }
}

extension IssueStatus {
    var color: Color {
        switch self {
        case .open: return Theme.danger
        case .inRepair: return Theme.amber
        case .resolved: return Theme.emerald
        }
    }

    var icon: String {
        switch self {
        case .open: return "exclamationmark.circle.fill"
        case .inRepair: return "wrench.and.screwdriver.fill"
        case .resolved: return "checkmark.seal.fill"
        }
    }
}
