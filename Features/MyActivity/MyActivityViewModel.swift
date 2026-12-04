import Foundation

enum ActivityTab: String, CaseIterable, Identifiable {
    case bookings = "My Bookings"
    case issues = "My Issues"

    var id: String { rawValue }
}

final class MyActivityViewModel: ObservableObject {
    @Published var selectedTab: ActivityTab = .bookings
    @Published var reportTarget: Asset?
    @Published var feedback: FeedbackMessage?

    func returnAsset(assetID: UUID, user: AppUser, store: DataStore) {
        do {
            try store.returnAsset(assetID: assetID, userID: user.id)
            feedback = FeedbackMessage(title: "Returned", message: "The equipment has been returned and is available to others.")
        } catch {
            feedback = FeedbackMessage(title: "Could not return", message: error.localizedDescription)
        }
    }
}
