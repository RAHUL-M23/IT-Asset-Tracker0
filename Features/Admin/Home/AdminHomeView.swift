import SwiftUI

/// Tab layout for the Admin / Manager role.
struct AdminHomeView: View {
    @EnvironmentObject private var store: DataStore

    var body: some View {
        TabView {
            AdminAssetsView()
                .tabItem { Label("Assets", systemImage: "shippingbox.fill") }
            IssueManagementView()
                .tabItem { Label("Issues", systemImage: "wrench.and.screwdriver.fill") }
                .badge(store.openIssueCount)
            UsersListView()
                .tabItem { Label("Users", systemImage: "person.3.fill") }
            ReportsView()
                .tabItem { Label("Reports", systemImage: "chart.bar.doc.horizontal.fill") }
            ProfileView()
                .tabItem { Label("Profile", systemImage: "person.crop.circle.fill") }
        }
        .tint(Theme.emerald)
    }
}
