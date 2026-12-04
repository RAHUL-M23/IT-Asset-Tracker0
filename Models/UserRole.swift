import Foundation

/// The two access levels supported by the app (RBAC).
enum UserRole: String, CaseIterable, Identifiable, Codable {
    case admin
    case employee

    var id: String { rawValue }

    var title: String {
        switch self {
        case .admin: return "Admin / Manager"
        case .employee: return "User (Employee)"
        }
    }

    var shortTitle: String {
        switch self {
        case .admin: return "Admin"
        case .employee: return "Employee"
        }
    }

    var icon: String {
        switch self {
        case .admin: return "person.badge.key.fill"
        case .employee: return "person.fill"
        }
    }
}
