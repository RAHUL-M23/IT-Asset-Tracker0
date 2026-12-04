import SwiftUI

/// Tab layout for the Employee role.
struct UserHomeView: View {
    var body: some View {
        TabView {
            UserCatalogView()
                .tabItem { Label("Catalog", systemImage: "square.grid.2x2.fill") }
            MyActivityView()
                .tabItem { Label("My Activity", systemImage: "clock.arrow.circlepath") }
            ProfileView()
                .tabItem { Label("Profile", systemImage: "person.crop.circle.fill") }
        }
        .tint(Theme.emerald)
    }
}
