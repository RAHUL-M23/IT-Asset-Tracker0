import Foundation

enum AssetCategory: String, CaseIterable, Identifiable, Codable {
    case laptop = "Laptop"
    case monitor = "Monitor"
    case peripheral = "Peripheral"
    case networking = "Networking"
    case printer = "Printer"
    case mobile = "Mobile Device"

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .laptop: return "laptopcomputer"
        case .monitor: return "display"
        case .peripheral: return "keyboard"
        case .networking: return "network"
        case .printer: return "printer.fill"
        case .mobile: return "ipad"
        }
    }
}

enum AssetStatus: String, CaseIterable, Identifiable, Codable {
    case available = "Available"
    case inUse = "In Use"
    case underRepair = "Under Repair"

    var id: String { rawValue }
}

/// An IT / office equipment record.
struct Asset: Identifiable, Hashable {
    let id: UUID
    var tag: String
    var name: String
    var category: AssetCategory
    var serialNumber: String
    var specs: String
    var purchasePrice: Double
    var purchaseDate: Date
    var status: AssetStatus
    var currentUserID: UUID?
    var currentTechnician: String?

    /// Text encoded inside the asset's QR code.
    var qrPayload: String { Asset.makeQRPayload(tag: tag, serial: serialNumber) }

    static func makeQRPayload(tag: String, serial: String) -> String {
        "ITAT|\(tag)|\(serial)"
    }
}
