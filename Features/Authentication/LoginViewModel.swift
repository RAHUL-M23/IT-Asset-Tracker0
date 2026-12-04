import Foundation

final class LoginViewModel: ObservableObject {
    @Published var email = ""
    @Published var password = ""
    @Published var selectedRole: UserRole = .admin
    @Published var showPassword = false
    @Published var didAttempt = false
    @Published var errorMessage: String?
    @Published var isAuthenticating = false

    private let biometric = BiometricService()

    var biometricName: String { biometric.biometryName }

    var emailError: String? { didAttempt ? Validators.emailError(email) : nil }
    var passwordError: String? { didAttempt ? Validators.passwordError(password) : nil }

    /// Validates the form and checks the credentials against registered users.
    func signIn(users: [AppUser]) -> AppUser? {
        didAttempt = true
        errorMessage = nil
        guard Validators.emailError(email) == nil, Validators.passwordError(password) == nil else { return nil }

        let normalized = email.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard let user = users.first(where: { $0.email.lowercased() == normalized && $0.password == password }) else {
            errorMessage = "Incorrect email or password."
            return nil
        }
        return user
    }

    /// Pre-fills the form with the demo account of the selected role.
    func fillDemoCredentials(users: [AppUser]) {
        guard let user = demoUser(users: users) else { return }
        email = user.email
        password = user.password
        errorMessage = nil
    }

    /// The first registered account for the selected role.
    func demoUser(users: [AppUser]) -> AppUser? {
        users.first { $0.role == selectedRole }
    }

    /// Face ID / Touch ID quick login for the selected demo role.
    func biometricSignIn(users: [AppUser]) async -> AppUser? {
        errorMessage = nil
        isAuthenticating = true
        defer { isAuthenticating = false }
        let result = await biometric.authenticate(reason: "Unlock IT Asset Tracker")
        switch result {
        case .success:
            return demoUser(users: users)
        case .failure(let error):
            errorMessage = error.localizedDescription
            return nil
        }
    }
}
