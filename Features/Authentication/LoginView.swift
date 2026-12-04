import SwiftUI

struct LoginView: View {
    @EnvironmentObject private var store: DataStore
    @EnvironmentObject private var session: SessionStore
    @StateObject private var viewModel = LoginViewModel()

    var body: some View {
        ZStack {
            AppBackground()
            ScrollView {
                VStack(spacing: 22) {
                    header
                    credentialsCard
                    demoCard
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 30)
            }
            .scrollDismissesKeyboard(.interactively)
        }
        .preferredColorScheme(.dark)
    }

    // MARK: - Sections

    private var header: some View {
        VStack(spacing: 10) {
            Image(systemName: "laptopcomputer.and.iphone")
                .font(.system(size: 46, weight: .semibold))
                .foregroundStyle(Theme.accentGradient)
            Text("Welcome Back")
                .font(.system(size: 30, weight: .bold, design: .rounded))
            Text("Sign in to manage and track office equipment")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(.top, 30)
    }

    private var credentialsCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            field(title: "Email", icon: "envelope.fill", error: viewModel.emailError) {
                TextField("you@company.com", text: $viewModel.email)
                    .keyboardType(.emailAddress)
                    .textContentType(.emailAddress)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
            }

            field(title: "Password", icon: "lock.fill", error: viewModel.passwordError) {
                HStack {
                    Group {
                        if viewModel.showPassword {
                            TextField("Password", text: $viewModel.password)
                        } else {
                            SecureField("Password", text: $viewModel.password)
                        }
                    }
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()

                    Button {
                        viewModel.showPassword.toggle()
                    } label: {
                        Image(systemName: viewModel.showPassword ? "eye.slash.fill" : "eye.fill")
                            .foregroundStyle(.secondary)
                    }
                    .buttonStyle(.plain)
                }
            }

            if let message = viewModel.errorMessage {
                Label(message, systemImage: "exclamationmark.triangle.fill")
                    .font(.footnote)
                    .foregroundStyle(Theme.danger)
            }

            Button("Sign In") {
                if let user = viewModel.signIn(users: store.users) {
                    session.signIn(user)
                }
            }
            .buttonStyle(PrimaryButtonStyle())
        }
        .glassCard(padding: 18)
    }

    private var demoCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            SectionHeader(title: "Quick Demo Login", systemImage: "bolt.fill")

            Picker("Role", selection: $viewModel.selectedRole) {
                ForEach(UserRole.allCases) { role in
                    Text(role.shortTitle).tag(role)
                }
            }
            .pickerStyle(.segmented)

            Text("Selected role: \(viewModel.selectedRole.title)")
                .font(.footnote)
                .foregroundStyle(.secondary)

            Button {
                if let user = viewModel.demoUser(users: store.users) {
                    session.signIn(user)
                }
            } label: {
                Label("Continue as \(viewModel.selectedRole.shortTitle)", systemImage: viewModel.selectedRole.icon)
            }
            .buttonStyle(SecondaryButtonStyle())

            HStack(spacing: 10) {
                Button {
                    viewModel.fillDemoCredentials(users: store.users)
                } label: {
                    Label("Fill Credentials", systemImage: "text.badge.plus")
                }
                .buttonStyle(SecondaryButtonStyle(tint: Theme.blue))

                Button {
                    Task {
                        if let user = await viewModel.biometricSignIn(users: store.users) {
                            session.signIn(user)
                        }
                    }
                } label: {
                    Label(viewModel.biometricName, systemImage: "faceid")
                }
                .buttonStyle(SecondaryButtonStyle(tint: Theme.blue))
                .disabled(viewModel.isAuthenticating)
            }
            .font(.subheadline)
        }
        .glassCard(padding: 18)
    }

    // MARK: - Helpers

    private func field<Content: View>(title: String, icon: String, error: String?,
                                      @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.footnote.weight(.semibold))
                .foregroundStyle(.secondary)
            HStack(spacing: 10) {
                Image(systemName: icon)
                    .foregroundStyle(Theme.emerald)
                    .frame(width: 20)
                content()
            }
            .padding(12)
            .background(Color.white.opacity(0.08), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .strokeBorder(error == nil ? Color.white.opacity(0.12) : Theme.danger, lineWidth: 1)
            )
            if let error {
                Text(error)
                    .font(.caption)
                    .foregroundStyle(Theme.danger)
            }
        }
    }
}
