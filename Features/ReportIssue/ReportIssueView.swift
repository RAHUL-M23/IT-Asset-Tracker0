import SwiftUI

/// Sheet where an employee raises a problem with equipment they have used.
struct ReportIssueView: View {
    let asset: Asset

    @EnvironmentObject private var store: DataStore
    @EnvironmentObject private var session: SessionStore
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel = ReportIssueViewModel()

    var body: some View {
        NavigationStack {
            Form {
                Section("Equipment") {
                    LabeledContent("Name", value: asset.name)
                    LabeledContent("Asset Tag", value: asset.tag)
                }

                Section("Severity") {
                    Picker("Severity", selection: $viewModel.severity) {
                        ForEach(IssueSeverity.allCases) { level in
                            Text(level.title).tag(level)
                        }
                    }
                    .pickerStyle(.segmented)
                }

                Section("Describe the problem") {
                    TextEditor(text: $viewModel.issueDescription)
                        .frame(minHeight: 120)
                    if let error = viewModel.descriptionError {
                        Text(error).font(.caption).foregroundStyle(Theme.danger)
                    }
                }

                Section("Reported at") {
                    Label(Formatters.dateTime(viewModel.openedAt), systemImage: "clock")
                }

                if let message = viewModel.errorMessage {
                    Section {
                        Text(message).foregroundStyle(Theme.danger)
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .background(AppBackground())
            .navigationTitle("Report Issue")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Submit") {
                        guard let user = session.currentUser else { return }
                        if viewModel.submit(assetID: asset.id, userID: user.id, store: store) {
                            dismiss()
                        }
                    }
                    .fontWeight(.semibold)
                }
            }
        }
    }
}
