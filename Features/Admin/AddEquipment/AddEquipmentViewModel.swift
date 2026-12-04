import Foundation

final class AddEquipmentViewModel: ObservableObject {
    @Published var name = ""
    @Published var category: AssetCategory = .laptop
    @Published var serialNumber = ""
    @Published var priceText = ""
    @Published var purchaseDate = Date()
    @Published var specs = ""
    @Published var didAttempt = false
    @Published var errorMessage: String?

    var nameError: String? { didAttempt ? Validators.requiredError(name, field: "Asset name", minLength: 2) : nil }
    var serialError: String? { didAttempt ? Validators.requiredError(serialNumber, field: "Serial number", minLength: 3) : nil }
    var priceError: String? { didAttempt ? Validators.amountError(priceText, field: "Purchase price") : nil }

    var hasSerial: Bool {
        !serialNumber.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    /// Saves the asset; returns `true` on success.
    func save(store: DataStore) -> Bool {
        didAttempt = true
        errorMessage = nil
        guard Validators.requiredError(name, field: "Asset name", minLength: 2) == nil,
              Validators.requiredError(serialNumber, field: "Serial number", minLength: 3) == nil,
              Validators.amountError(priceText, field: "Purchase price") == nil,
              let price = Validators.parseAmount(priceText) else {
            return false
        }
        do {
            try store.addAsset(name: name.trimmingCharacters(in: .whitespacesAndNewlines),
                               category: category,
                               serialNumber: serialNumber,
                               price: price,
                               purchaseDate: purchaseDate,
                               specs: specs.trimmingCharacters(in: .whitespacesAndNewlines))
            return true
        } catch {
            errorMessage = error.localizedDescription
            return false
        }
    }
}
