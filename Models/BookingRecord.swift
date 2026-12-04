import Foundation

/// One usage session of an asset by a user.
struct BookingRecord: Identifiable, Hashable {
    let id: UUID
    let assetID: UUID
    let userID: UUID
    var startDate: Date
    var endDate: Date?

    var isActive: Bool { endDate == nil }
}
