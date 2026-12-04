import SwiftUI

/// Sheet: mark the asset "Under Repair", assign a technician and log the service date & time.
struct StartRepairView: View {
    let issue: IssueReport

    @EnvironmentObject private var store: DataStore
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel = StartRepairViewModel()

    private var technicianOptions: [String] {
        AppConstants.technicians + [AppConstants.otherTechnicianOption]
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Issue") {
                    LabeledContent("Asset", value: store.assetName(id: issue.assetID))
                    Text(issue.summary).font(.subheadline)
                }

                Section("Technician / Maintenance Person") {
                    Picker("Technician", selection: $viewModel.selectedTechnician) {
                        ForEach(technicianOptions, id: \.self) { name in
                            Text(name).tag(name)
                        }
                    }
                    if viewModel.isCustom {
                        TextField("Technician name", text: $viewModel.customTechnician)
                        if let error = viewModel.technicianError {
                            Text(error).font(.caption).foregroundStyle(Theme.danger)
                        }
                    }
                }

                Section("Service Date & Time") {
                    DatePicker("Scheduled", selection: $viewModel.serviceDate,
                               displayedComponents: [.date, .hourAndMinute])
                }

                Section {
                    Label("Status will change to Under Repair", systemImage: "wrench.and.screwdriver.fill")
                        .font(.footnote)
                        .foregroundStyle(Theme.amber)
                }

                if let message = viewModel.errorMessage {
                    Section { Text(message).foregroundStyle(Theme.danger) }
                }
            }
            .scrollContentBackground(.hidden)
            .background(AppBackground())
            .navigationTitle("Start Repair")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Confirm") {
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
