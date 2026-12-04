import Foundation

/// A bundle of initial records used to pre-load the store.
struct SeedBundle {
    var users: [AppUser]
    var assets: [Asset]
    var bookings: [BookingRecord]
    var issues: [IssueReport]
    var maintenance: [MaintenanceRecord]
}

/// Realistic mock data so the app is fully usable right after launch.
enum SeedData {

    static func make() -> SeedBundle {
        let calendar = Calendar.current
        let now = Date()

        func ago(_ days: Int, hours: Int = 0) -> Date {
            let day = calendar.date(byAdding: .day, value: -days, to: now) ?? now
            return calendar.date(byAdding: .hour, value: -hours, to: day) ?? day
        }

        // MARK: Users
        let admin = AppUser(id: UUID(), name: "Priya Sharma", email: "admin@company.com", password: "Admin@123",
                            department: "IT Operations", role: .admin, joinedDate: ago(900))
        let arjun = AppUser(id: UUID(), name: "Arjun Mehta", email: "arjun@company.com", password: "User@123",
                            department: "Engineering", role: .employee, joinedDate: ago(540))
        let sneha = AppUser(id: UUID(), name: "Sneha Iyer", email: "sneha@company.com", password: "User@123",
                            department: "Design", role: .employee, joinedDate: ago(410))
        let rahul = AppUser(id: UUID(), name: "Rahul Verma", email: "rahul@company.com", password: "User@123",
                            department: "Finance", role: .employee, joinedDate: ago(300))
        let divya = AppUser(id: UUID(), name: "Divya Nair", email: "divya@company.com", password: "User@123",
                            department: "Human Resources", role: .employee, joinedDate: ago(220))
        let karthik = AppUser(id: UUID(), name: "Karthik Raj", email: "karthik@company.com", password: "User@123",
                              department: "Sales", role: .employee, joinedDate: ago(150))

        // MARK: Assets
        func makeAsset(_ tag: String, _ name: String, _ category: AssetCategory, _ serial: String,
                       _ price: Double, _ purchasedDaysAgo: Int, _ specs: String,
                       status: AssetStatus = .available, holder: UUID? = nil, technician: String? = nil) -> Asset {
            Asset(id: UUID(), tag: tag, name: name, category: category, serialNumber: serial, specs: specs,
                  purchasePrice: price, purchaseDate: ago(purchasedDaysAgo), status: status,
                  currentUserID: holder, currentTechnician: technician)
        }

        let a1 = makeAsset("AST-1001", "MacBook Pro 14\" M3 Pro", .laptop, "SN-MBP14-2231", 199900, 420,
                           "Apple M3 Pro, 18GB RAM, 512GB SSD, 14.2\" Liquid Retina XDR", status: .inUse, holder: arjun.id)
        let a2 = makeAsset("AST-1002", "Dell XPS 15", .laptop, "SN-XPS15-8842", 164990, 300,
                           "Intel Core i7, 32GB RAM, 1TB SSD, 15.6\" OLED")
        let a3 = makeAsset("AST-1003", "Lenovo ThinkPad T14", .laptop, "SN-TPT14-5510", 112000, 260,
                           "Ryzen 7 Pro, 16GB RAM, 512GB SSD, 14\" FHD", status: .inUse, holder: sneha.id)
        let a4 = makeAsset("AST-1004", "Dell UltraSharp U2723QE", .monitor, "SN-DU27-3391", 54990, 380,
                           "27\" 4K IPS Black, USB-C hub, 100% sRGB")
        let a5 = makeAsset("AST-1005", "LG 34\" UltraWide", .monitor, "SN-LG34-7720", 38500, 350,
                           "34\" WQHD 21:9, 144Hz, HDR10", status: .inUse, holder: rahul.id)
        let a6 = makeAsset("AST-1006", "Logitech MX Keys & MX Master 3S", .peripheral, "SN-LGMX-1198", 18500, 200,
                           "Wireless keyboard and mouse combo, Bluetooth + Logi Bolt")
        let a7 = makeAsset("AST-1007", "Cisco Catalyst 2960 Switch", .networking, "SN-CSC24-6604", 86000, 600,
                           "24-port Gigabit managed switch, 4x SFP uplinks")
        let a8 = makeAsset("AST-1008", "TP-Link Archer AX73", .networking, "SN-TPAX-4471", 12500, 150,
                           "Wi-Fi 6 AX5400 dual-band router, 6 antennas")
        let a9 = makeAsset("AST-1009", "HP LaserJet Pro M404dn", .printer, "SN-HPLJ-9083", 28900, 500,
                           "Monochrome laser, 40 ppm, duplex, Ethernet")
        let a10 = makeAsset("AST-1010", "iPad Air 11\" M2", .mobile, "SN-IPA11-2056", 64900, 120,
                            "Apple M2, 256GB, Wi-Fi + Cellular", status: .inUse, holder: divya.id)
        let a11 = makeAsset("AST-1011", "Jabra Evolve2 65 Headset", .peripheral, "SN-JBEV-3317", 21500, 95,
                            "Wireless stereo headset, ANC, USB-A Link adapter")
        let a12 = makeAsset("AST-1012", "Lenovo ThinkPad X1 Carbon", .laptop, "SN-X1C-7712", 158000, 330,
                            "Core Ultra 7, 32GB RAM, 1TB SSD, 14\" 2.8K OLED",
                            status: .underRepair, technician: "Ramesh Kumar")

        // MARK: Bookings (usage history)
        func booking(_ asset: Asset, _ user: AppUser, start: Date, end: Date? = nil) -> BookingRecord {
            BookingRecord(id: UUID(), assetID: asset.id, userID: user.id, startDate: start, endDate: end)
        }

        let bookings: [BookingRecord] = [
            booking(a1, arjun, start: ago(12)),
            booking(a3, sneha, start: ago(30)),
            booking(a5, rahul, start: ago(6)),
            booking(a10, divya, start: ago(3)),
            booking(a2, rahul, start: ago(80), end: ago(50)),
            booking(a2, arjun, start: ago(45), end: ago(20)),
            booking(a6, sneha, start: ago(60), end: ago(35)),
            booking(a12, karthik, start: ago(40), end: ago(9)),
            booking(a9, divya, start: ago(25), end: ago(18)),
            booking(a11, karthik, start: ago(15), end: ago(10))
        ]

        // MARK: Issues
        let i1 = IssueReport(id: UUID(), assetID: a2.id, userID: rahul.id,
                             summary: "Laptop shuts down randomly when running on battery power.",
                             severity: .high, reportedAt: ago(52), status: .resolved)
        let i2 = IssueReport(id: UUID(), assetID: a9.id, userID: divya.id,
                             summary: "Paper jam error keeps appearing even after clearing the tray.",
                             severity: .medium, reportedAt: ago(19), status: .resolved)
        let i3 = IssueReport(id: UUID(), assetID: a12.id, userID: karthik.id,
                             summary: "Screen flickers continuously and several keyboard keys are unresponsive.",
                             severity: .critical, reportedAt: ago(10), status: .inRepair)
        let i4 = IssueReport(id: UUID(), assetID: a1.id, userID: arjun.id,
                             summary: "Battery drains very quickly, dropping about 20% within an hour.",
                             severity: .medium, reportedAt: ago(1, hours: 3), status: .open)

        // MARK: Maintenance
        let m1 = MaintenanceRecord(id: UUID(), assetID: a2.id, issueID: i1.id, usedByUserID: rahul.id,
                                   technician: "Suresh Babu", serviceDate: ago(50), repairCost: 8500,
                                   resolutionNotes: "Replaced faulty battery and updated BIOS firmware.",
                                   completedDate: ago(48))
        let m2 = MaintenanceRecord(id: UUID(), assetID: a9.id, issueID: i2.id, usedByUserID: divya.id,
                                   technician: "Anitha Devi", serviceDate: ago(18), repairCost: 3200,
                                   resolutionNotes: "Replaced pickup roller assembly and cleaned the paper feed path.",
                                   completedDate: ago(17))
        let m3 = MaintenanceRecord(id: UUID(), assetID: a12.id, issueID: i3.id, usedByUserID: karthik.id,
                                   technician: "Ramesh Kumar", serviceDate: ago(8), repairCost: nil,
                                   resolutionNotes: "", completedDate: nil)

        return SeedBundle(
            users: [admin, arjun, sneha, rahul, divya, karthik],
            assets: [a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11, a12],
            bookings: bookings,
            issues: [i1, i2, i3, i4],
            maintenance: [m1, m2, m3]
        )
    }
}
