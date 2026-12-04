import Foundation

final class UsersViewModel: ObservableObject {
    @Published var searchText = ""

    func filteredUsers(_ users: [AppUser]) -> [AppUser] {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        return users
            .filter { user in
                query.isEmpty
                    || user.name.lowercased().contains(query)
                    || user.email.lowercased().contains(query)
                    || user.department.lowercased().contains(query)
            }
            .sorted { lhs, rhs in
                if lhs.role != rhs.role { return lhs.role == .admin }
                return lhs.name < rhs.name
            }
    }
}
