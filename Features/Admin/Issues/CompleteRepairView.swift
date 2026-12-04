import SwiftUI

/// Sheet: record repair cost + resolution notes and return the asset to "Available".
struct CompleteRepairView: View {
    let issue: IssueReport

    @EnvironmentObject private var store: DataStore
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel = CompleteRepairViewModel()

    var body: some View {
        NavigationStack {
            Form {
                Section("Repair") {
                    LabeledContent("Asset", value: store.assetName(id: issue.assetID))
                    if let job = store.maintenanceRecord(forIssue: issue) {
                        LabeledContent("Technician", value: job.technician)
                        LabeledContent("Service Date", value: Formatters.dateTime(job.serviceDate))
                    }
                }

                Section("Repair / Maintenance Amount") {
                    HStack {
                        Text("₹").foregroundStyle(.secondary)
                        TextField("0", text: $viewModel.costText)
                            .keyboardType(.decimalPad)
                    }
                    if let error = viewModel.costError {
                        Text(error).font(.caption).foregroundStyle(Theme.danger)
                    }
                }

                Section("Resolution Notes") {
                    TextEditor(text: $viewModel.notes)
                        .frame(minHeight: 100)
                    if let error = viewModel.notesError {
                        Text(error).font(.caption).foregroundStyle(Theme.danger)
                    }
                }

                Section {
                    Label("Status will change back to Available", systemImage: "checkmark.circle.fill")
                        .font(.footnote)
                        .foregroundStyle(Theme.emerald)
                }

                if let message = viewModel.errorMessage {
                    Section { Text(message).foregroundStyle(Theme.danger) }
                }
            }
            .scrollContentBackground(.hidden)
            .background(AppBackground())
            .navigationTitle("Complete Repair")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Mark Repaired") {
                        if viewModel.submit(issue: issue, store: store) {
                            dismiss()
                        }
                    }
                    .fontWeight(.semibold)
                }
            }
        }
    }
}
