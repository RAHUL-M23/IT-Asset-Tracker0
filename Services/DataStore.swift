import Foundation

/// Single source of truth for all app data (in-memory, pre-loaded with mock data).
/// Injected into the view hierarchy as an environment object so every screen
/// updates together whenever data changes.
final class DataStore: ObservableObject {

    @Published private(set) var users: [AppUser]
    @Published private(set) var assets: [Asset]
    @Published private(set) var bookings: [BookingRecord]
    @Published private(set) var issues: [IssueReport]
    @Published private(set) var maintenance: [MaintenanceRecord]

    private var tagCounter: Int

    init(seed: SeedBundle = SeedData.make()) {
        users = seed.users
        assets = seed.assets
        bookings = seed.bookings
        issues = seed.issues
        maintenance = seed.maintenance
        tagCounter = 1000 + seed.assets.count
    }

    // MARK: - Lookups

    var nextAssetTag: String { "AST-\(tagCounter + 1)" }

    func asset(id: UUID) -> Asset? {
        assets.first { $0.id == id }
    }

    func user(id: UUID?) -> AppUser? {
        guard let id else { return nil }
        return users.first { $0.id == id }
    }

    func userName(id: UUID?) -> String {
        user(id: id)?.name ?? "Unknown"
    }

    func assetName(id: UUID) -> String {
        asset(id: id)?.name ?? "Unknown Asset"
    }

    func bookings(forUser userID: UUID) -> [BookingRecord] {
        bookings.filter { $0.userID == userID }.sorted { $0.startDate > $1.startDate }
    }

    func bookings(forAsset assetID: UUID) -> [BookingRecord] {
        bookings.filter { $0.assetID == assetID }.sorted { $0.startDate > $1.startDate }
    }

    func issues(forUser userID: UUID) -> [IssueReport] {
        issues.filter { $0.userID == userID }.sorted { $0.reportedAt > $1.reportedAt }
    }

    func issues(forAsset assetID: UUID) -> [IssueReport] {
        issues.filter { $0.assetID == assetID }.sorted { $0.reportedAt > $1.reportedAt }
    }

    func hasUsed(userID: UUID, assetID: UUID) -> Bool {
        bookings.contains { $0.userID == userID && $0.assetID == assetID }
    }

    func activeMaintenance(forAsset assetID: UUID) -> MaintenanceRecord? {
        maintenance.first { $0.assetID == assetID && $0.isActive }
    }

    func maintenanceRecord(forIssue issue: IssueReport) -> MaintenanceRecord? {
        if let linked = maintenance.first(where: { $0.issueID == issue.id }) {
            return linked
        }
        return maintenance
            .filter { $0.assetID == issue.assetID }
            .sorted { $0.serviceDate > $1.serviceDate }
            .first
    }

    func isFlagged(assetID: UUID) -> Bool {
        issues.contains { $0.assetID == assetID && $0.status == .open }
    }

    // MARK: - Aggregates

    var totalAssetValue: Double {
        assets.reduce(0) { $0 + $1.purchasePrice }
    }

    var totalRepairSpend: Double {
        maintenance.reduce(0) { $0 + ($1.repairCost ?? 0) }
    }

    var activeRepairCount: Int {
        maintenance.filter { $0.isActive }.count
    }

    var openIssueCount: Int {
        issues.filter { $0.status == .open }.count
    }

    func count(for status: AssetStatus) -> Int {
        assets.filter { $0.status == status }.count
    }

    // MARK: - Employee actions

    /// Books an available asset for a user and logs the usage.
    func book(assetID: UUID, userID: UUID) throws {
        guard let index = assets.firstIndex(where: { $0.id == assetID }) else { throw StoreError.notFound }
        guard assets[index].status == .available else { throw StoreError.assetUnavailable }
        assets[index].status = .inUse
        assets[index].currentUserID = userID
        bookings.append(BookingRecord(id: UUID(), assetID: assetID, userID: userID, startDate: Date(), endDate: nil))
    }

    /// Returns an asset that the user is currently holding.
    func returnAsset(assetID: UUID, userID: UUID) throws {
        guard let index = assets.firstIndex(where: { $0.id == assetID }) else { throw StoreError.notFound }
        guard assets[index].status == .inUse, assets[index].currentUserID == userID else {
            throw StoreError.notCurrentHolder
        }
        assets[index].status = .available
        assets[index].currentUserID = nil
        if let bookingIndex = bookings.firstIndex(where: { $0.assetID == assetID && $0.userID == userID && $0.isActive }) {
            bookings[bookingIndex].endDate = Date()
        }
    }

    /// Logs a problem report. This flags the asset for the admin.
    func reportIssue(assetID: UUID, userID: UUID, summary: String, severity: IssueSeverity) throws {
        guard asset(id: assetID) != nil else { throw StoreError.notFound }
        let report = IssueReport(id: UUID(), assetID: assetID, userID: userID, summary: summary,
                                 severity: severity, reportedAt: Date(), status: .open)
        issues.append(report)
    }

    // MARK: - Admin actions

    /// Registers a new asset and returns it.
    @discardableResult
    func addAsset(name: String, category: AssetCategory, serialNumber: String,
                  price: Double, purchaseDate: Date, specs: String) throws -> Asset {
        let serial = serialNumber.trimmingCharacters(in: .whitespacesAndNewlines)
        if assets.contains(where: { $0.serialNumber.caseInsensitiveCompare(serial) == .orderedSame }) {
            throw StoreError.duplicateSerial
        }
        tagCounter += 1
        let asset = Asset(id: UUID(), tag: "AST-\(tagCounter)", name: name, category: category,
                          serialNumber: serial, specs: specs, purchasePrice: price,
                          purchaseDate: purchaseDate, status: .available,
                          currentUserID: nil, currentTechnician: nil)
        assets.append(asset)
        return asset
    }

    /// Moves an asset to "Under Repair", assigns a technician and logs the service date/time.
    func startRepair(issueID: UUID, technician: String, serviceDate: Date) throws {
        guard let issueIndex = issues.firstIndex(where: { $0.id == issueID }) else { throw StoreError.notFound }
        let assetID = issues[issueIndex].assetID
        guard let assetIndex = assets.firstIndex(where: { $0.id == assetID }) else { throw StoreError.notFound }

        // The current user (if any) no longer holds the equipment.
        if let bookingIndex = bookings.firstIndex(where: { $0.assetID == assetID && $0.isActive }) {
            bookings[bookingIndex].endDate = Date()
        }
        assets[assetIndex].status = .underRepair
        assets[assetIndex].currentUserID = nil
        assets[assetIndex].currentTechnician = technician

        if let jobIndex = maintenance.firstIndex(where: { $0.assetID == assetID && $0.isActive }) {
            maintenance[jobIndex].technician = technician
            maintenance[jobIndex].serviceDate = serviceDate
        } else {
            maintenance.append(MaintenanceRecord(id: UUID(), assetID: assetID, issueID: issueID,
                                                 usedByUserID: issues[issueIndex].userID,
                                                 technician: technician, serviceDate: serviceDate,
                                                 repairCost: nil, resolutionNotes: "", completedDate: nil))
        }
        issues[issueIndex].status = .inRepair
    }

    /// Completes the repair, records the cost and notes, and returns the asset to "Available".
    func completeRepair(issueID: UUID, cost: Double, notes: String) throws {
        guard let issue = issues.first(where: { $0.id == issueID }) else { throw StoreError.notFound }
        let assetID = issue.assetID
        guard let jobIndex = maintenance.firstIndex(where: { $0.assetID == assetID && $0.isActive }) else {
            throw StoreError.noActiveRepair
        }
        guard let assetIndex = assets.firstIndex(where: { $0.id == assetID }) else { throw StoreError.notFound }

        maintenance[jobIndex].repairCost = cost
        maintenance[jobIndex].resolutionNotes = notes
        maintenance[jobIndex].completedDate = Date()

        for index in issues.indices where issues[index].assetID == assetID && issues[index].status != .resolved {
            issues[index].status = .resolved
        }
        assets[assetIndex].status = .available
        assets[assetIndex].currentTechnician = nil
        assets[assetIndex].currentUserID = nil
    }
}
