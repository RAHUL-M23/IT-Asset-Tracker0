import Foundation

/// Holds the authentication / navigation state of the whole app.
final class SessionStore: ObservableObject {
    @Published var currentUser: AppUser?
    @Published var splashDismissed = false

    func signIn(_ user: AppUser) {
        currentUser = user
    }

    func signOut() {
        currentUser = nil
    }
}
