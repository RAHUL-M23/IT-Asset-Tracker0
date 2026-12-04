import Foundation

enum StoreError: LocalizedError {
    case notFound
    case assetUnavailable
    case notCurrentHolder
    case duplicateSerial
    case noActiveRepair

    var errorDescription: String? {
        switch self {
        case .notFound: return "The requested record could not be found."
        case .assetUnavailable: return "This equipment is no longer available to book."
        case .notCurrentHolder: return "Only the current user can return this equipment."
        case .duplicateSerial: return "An asset with this serial number already exists."
        case .noActiveRepair: return "There is no active repair for this equipment."
        }
    }
}
