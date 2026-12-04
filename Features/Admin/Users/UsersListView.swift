import SwiftUI

/// Admin list of all registered users. Tap a user for their complete history.
struct UsersListView: View {
    @EnvironmentObject private var store: DataStore
    @StateObject private var viewModel = UsersViewModel()

    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVStack(spacing: 12) {
                    let users = viewModel.filteredUsers(store.users)
                    if users.isEmpty {
                        EmptyStateView(icon: "person.crop.circle.badge.questionmark", title: "No users found",
                                       message: "Try a different search term.")
                    } else {
                        ForEach(users) { user in
                            NavigationLink(value: user.id) {
                                userRow(user)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                .padding(.horizontal)
                .padding(.bottom, 24)
            }
            .background(AppBackground())
            .navigationTitle("Registered Users")
            .searchable(text: $viewModel.searchText, prompt: "Search name, email or department")
            .navigationDestination(for: UUID.self) { id in
                UserHistoryView(userID: id)
            }
        }
    }

    private func userRow(_ user: AppUser) -> some View {
        HStack(spacing: 14) {
            AvatarView(initials: user.initials)
            VStack(alignment: .leading, spacing: 4) {
                Text(user.name).font(.headline)
                Text("\(user.department) • \(user.email)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                HStack(spacing: 6) {
                    Pill(text: user.role.shortTitle, color: user.role == .admin ? Theme.amber : Theme.emerald,
                         icon: user.role.icon)
                    Pill(text: "\(store.bookings(forUser: user.id).count) bookings", color: Theme.blue)
                    Pill(text: "\(store.issues(forUser: user.id).count) issues", color: Theme.danger)
                }
            }
            Spacer(minLength: 0)
            Image(systemName: "chevron.right")
                .font(.footnote.weight(.semibold))
                .foregroundStyle(.tertiary)
        }
        .glassCard(padding: 14)
        .contentShape(Rectangle())
    }
}
