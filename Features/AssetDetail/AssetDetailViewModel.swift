import Foundation

final class AssetDetailViewModel: ObservableObject {
    @Published var showBookConfirmation = false
    @Published var showReturnConfirmation = false
    @Published var reportTarget: Asset?
    @Published var feedback: FeedbackMessage?

    func book(asset: Asset, user: AppUser, store: DataStore) {
        do {
            try store.book(assetID: asset.id, userID: user.id)
            feedback = FeedbackMessage(title: "Booked", message: "\(asset.name) is now assigned to you. Your usage has been logged.")
        } catch {
            feedback = FeedbackMessage(title: "Could not book", message: error.localizedDescription)
        }
    }

    func returnAsset(asset: Asset, user: AppUser, store: DataStore) {
        do {
            try store.returnAsset(assetID: asset.id, userID: user.id)
            feedback = FeedbackMessage(title: "Returned", message: "\(asset.name) is available again. Thanks!")
        } catch {
            feedback = FeedbackMessage(title: "Could not return", message: error.localizedDescription)
        }
    }

    /// Users can report issues only for equipment they have used (or are using).
    func canReport(asset: Asset, user: AppUser, store: DataStore) -> Bool {
        user.role == .employee && store.hasUsed(userID: user.id, assetID: asset.id)
    }
}
