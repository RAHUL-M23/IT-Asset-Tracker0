import SwiftUI

/// Switches between Splash → Login → role-based home.
struct RootView: View {
    @EnvironmentObject private var session: SessionStore

    var body: some View {
        ZStack {
            if let user = session.currentUser {
                MainContainerView(role: user.role)
                    .transition(.opacity)
            } else {
                LoginView()
                    .transition(.opacity)
            }

            if !session.splashDismissed {
                SplashView {
                    session.splashDismissed = true
                }
                .zIndex(1)
            }
        }
        .animation(.easeInOut(duration: 0.35), value: session.currentUser?.id)
    }
}

/// Role-based access control: each role gets its own tab experience.
struct MainContainerView: View {
    let role: UserRole

    var body: some View {
        switch role {
        case .admin:
            AdminHomeView()
        case .employee:
            UserHomeView()
        }
    }
}
