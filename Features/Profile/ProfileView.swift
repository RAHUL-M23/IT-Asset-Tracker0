import SwiftUI

/// Account tab shared by both roles.
struct ProfileView: View {
    @EnvironmentObject private var session: SessionStore
    @State private var showSignOutConfirmation = false

    var body: some View {
        NavigationStack {
            ScrollView {
                if let user = session.currentUser {
                    VStack(spacing: 16) {
                        VStack(spacing: 10) {
                            AvatarView(initials: user.initials, size: 84)
                            Text(user.name).font(.title2.bold())
                            Pill(text: user.role.title, color: Theme.emerald, icon: user.role.icon)
                        }
                        .frame(maxWidth: .infinity)
                        .glassCard()

                        VStack(alignment: .leading, spacing: 12) {
                            InfoRow(label: "Email", value: user.email)
                            InfoRow(label: "Department", value: user.department)
                            InfoRow(label: "Member Since", value: Formatters.date(user.joinedDate))
                        }
                        .glassCard()

                        Button(role: .destructive) {
                            showSignOutConfirmation = true
                        } label: {
                            Label("Sign Out", systemImage: "rectangle.portrait.and.arrow.right")
                        }
                        .buttonStyle(SecondaryButtonStyle(tint: Theme.danger))
                    }
                    .padding()
                }
            }
            .background(AppBackground())
            .navigationTitle("Profile")
            .confirmationDialog("Sign out of IT Asset Tracker?", isPresented: $showSignOutConfirmation,
                                titleVisibility: .visible) {
                Button("Sign Out", role: .destructive) { session.signOut() }
                Button("Cancel", role: .cancel) {}
            }
        }
    }
}
