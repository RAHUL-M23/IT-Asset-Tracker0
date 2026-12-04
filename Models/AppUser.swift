import Foundation

/// A registered user of the application.
struct AppUser: Identifiable, Hashable {
    let id: UUID
    var name: String
    var email: String
    var password: String
    var department: String
    var role: UserRole
    var joinedDate: Date

    var initials: String {
        let letters = name.split(separator: " ").prefix(2).compactMap { $0.first }
        return String(letters).uppercased()
    }
}
