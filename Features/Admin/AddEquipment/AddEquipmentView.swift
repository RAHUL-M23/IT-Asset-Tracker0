import SwiftUI

struct AddEquipmentView: View {
    @EnvironmentObject private var store: DataStore
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel = AddEquipmentViewModel()

    var body: some View {
        NavigationStack {
            Form {
                Section("Equipment") {
                    TextField("Asset name", text: $viewModel.name)
                    errorText(viewModel.nameError)

                    Picker("Category", selection: $viewModel.category) {
                        ForEach(AssetCategory.allCases) { category in
                            Label(category.rawValue, systemImage: category.icon).tag(category)
                        }
                    }

                    TextField("Serial number", text: $viewModel.serialNumber)
                        .textInputAutocapitalization(.characters)
                        .autocorrectionDisabled()
                    errorText(viewModel.serialError)
                }

                Section("Purchase") {
                    HStack {
                        Text("₹")
                            .foregroundStyle(.secondary)
                        TextField("Initial purchase price", text: $viewModel.priceText)
                            .keyboardType(.decimalPad)
                    }
                    errorText(viewModel.priceError)

                    DatePicker("Purchase date", selection: $viewModel.purchaseDate,
                               in: ...Date(), displayedComponents: .date)
                }

                Section("Specifications (optional)") {
                    TextEditor(text: $viewModel.specs)
                        .frame(minHeight: 80)
                }

                Section("Asset Tag & QR Code") {
                    LabeledContent("Auto-generated tag", value: store.nextAssetTag)
                    if viewModel.hasSerial {
                        HStack {
                            Spacer()
                            QRCodeView(payload: Asset.makeQRPayload(tag: store.nextAssetTag,
                                                                    serial: viewModel.serialNumber.trimmingCharacters(in: .whitespacesAndNewlines)),
                                       size: 130)
                            Spacer()
                        }
                        .listRowBackground(Color.clear)
                    } else {
                        Text("Enter a serial number to preview the QR code.")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }
                }

                if let message = viewModel.errorMessage {
                    Section {
                        Text(message).foregroundStyle(Theme.danger)
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .background(AppBackground())
            .navigationTitle("Add Equipment")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        if viewModel.save(store: store) {
                            dismiss()
                        }
                    }
                    .fontWeight(.semibold)
                }
            }
        }
    }

    @ViewBuilder
    private func errorText(_ message: String?) -> some View {
        if let message {
            Text(message)
                .font(.caption)
                .foregroundStyle(Theme.danger)
        }
    }
}
