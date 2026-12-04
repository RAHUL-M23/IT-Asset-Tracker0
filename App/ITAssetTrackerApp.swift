import SwiftUI

@main
struct ITAssetTrackerApp: App {
    @StateObject private var store = DataStore()
    @StateObject private var session = SessionStore()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(store)
                .environmentObject(session)
        }
    }
}
