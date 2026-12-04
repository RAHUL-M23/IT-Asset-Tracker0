import SwiftUI

/// Shared detail screen for both roles. Employees get booking / return / report actions,
/// admins additionally see the holder, technician and full usage history.
struct AssetDetailView: View {
    let assetID: UUID

    @EnvironmentObject private var store: DataStore
    @EnvironmentObject private var session: SessionStore
    @StateObject private var viewModel = AssetDetailViewModel()

    var body: some View {
        Group {
            if let asset = store.asset(id: assetID) {
                content(for: asset)
            } else {
                EmptyStateView(icon: "questionmark.folder", title: "Asset not found",
                               message: "This equipment is no longer in the inventory.")
            }
        }
        .background(AppBackground())
        .navigationTitle("Asset Details")
        .navigationBarTitleDisplayMode(.inline)
        .feedbackAlert($viewModel.feedback)
        .sheet(item: $viewModel.reportTarget) { asset in
            ReportIssueView(asset: asset)
        }
    }

    // MARK: - Content

    @ViewBuilder
    private func content(for asset: Asset) -> some View {
        let user = session.currentUser
        let isAdmin = user?.role == .admin

        ScrollView {
            VStack(spacing: 16) {
                headerCard(asset)

                if let user, !isAdmin {
                    employeeActions(asset: asset, user: user)
                }

                qrCard(asset)
                detailsCard(asset, isAdmin: isAdmin)

                if !asset.specs.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        SectionHeader(title: "Specifications", systemImage: "cpu")
                        Text(asset.specs)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .glassCard()
                }

                if isAdmin {
                    adminHistory(asset)
                }
            }
            .padding()
        }
        .confirmationDialog("Book \(asset.name)?", isPresented: $viewModel.showBookConfirmation, titleVisibility: .visible) {
            Button("Book Now") {
                if let user { viewModel.book(asset: asset, user: user, store: store) }
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("The asset will be marked In Use and logged in your history.")
        }
        .confirmationDialog("Return \(asset.name)?", isPresented: $viewModel.showReturnConfirmation, titleVisibility: .visible) {
            Button("Return Asset") {
                if let user { viewModel.returnAsset(asset: asset, user: user, store: store) }
            }
            Button("Cancel", role: .cancel) {}
        }
    }

    private func headerCard(_ asset: Asset) -> some View {
        HStack(spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 16, style: .continuous).fill(Theme.emerald.opacity(0.15))
                Image(systemName: asset.category.icon)
                    .font(.system(size: 30))
                    .foregroundStyle(Theme.accentGradient)
            }
            .frame(width: 66, height: 66)

            VStack(alignment: .leading, spacing: 6) {
                Text(asset.name).font(.title3.bold())
                Text("\(asset.tag) • \(asset.category.rawValue)")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                StatusBadge(status: asset.status)
            }
            Spacer(minLength: 0)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .glassCard()
    }

    @ViewBuilder
    private func employeeActions(asset: Asset, user: AppUser) -> some View {
        VStack(spacing: 10) {
            switch asset.status {
            case .available:
                Button {
                    viewModel.showBookConfirmation = true
                } label: {
                    Label("Book / Request This Asset", systemImage: "calendar.badge.plus")
                }
                .buttonStyle(PrimaryButtonStyle())

            case .inUse:
                if asset.currentUserID == user.id {
                    Button {
                        viewModel.showReturnConfirmation = true
                    } label: {
                        Label("Return Asset", systemImage: "arrow.uturn.backward.circle")
                    }
                    .buttonStyle(PrimaryButtonStyle(tint: Theme.blue))
                } else {
                    infoNote("Currently in use by \(store.userName(id: asset.currentUserID)).", icon: "person.fill")
                }

            case .underRepair:
                infoNote("This equipment is being repaired and cannot be booked right now.", icon: "wrench.and.screwdriver.fill")
            }

            if viewModel.canReport(asset: asset, user: user, store: store) {
                Button {
                    viewModel.reportTarget = asset
                } label: {
                    Label("Report Issue", systemImage: "exclamationmark.bubble.fill")
                }
                .buttonStyle(SecondaryButtonStyle(tint: Theme.amber))
            }
        }
    }

    private func infoNote(_ text: String, icon: String) -> some View {
        Label(text, systemImage: icon)
            .font(.subheadline)
            .foregroundStyle(.secondary)
            .frame(maxWidth: .infinity, alignment: .leading)
            .glassCard()
    }

    private func qrCard(_ asset: Asset) -> some View {
        VStack(spacing: 10) {
            SectionHeader(title: "Asset QR Code", systemImage: "qrcode")
            QRCodeView(payload: asset.qrPayload, size: 150)
            Text(asset.qrPayload)
                .font(.caption2.monospaced())
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .glassCard()
    }

    private func detailsCard(_ asset: Asset, isAdmin: Bool) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(title: "Details", systemImage: "info.circle")
            InfoRow(label: "Serial Number", value: asset.serialNumber)
            InfoRow(label: "Purchase Date", value: Formatters.date(asset.purchaseDate))
            if isAdmin {
                InfoRow(label: "Purchase Price", value: Formatters.rupees(asset.purchasePrice))
            }
            if asset.status == .inUse {
                InfoRow(label: "In Use By", value: store.userName(id: asset.currentUserID))
            }
            if asset.status == .underRepair, let technician = asset.currentTechnician {
                InfoRow(label: "Maintained By", value: technician)
                if let job = store.activeMaintenance(forAsset: asset.id) {
                    InfoRow(label: "Service Date", value: Formatters.dateTime(job.serviceDate))
                }
            }
        }
        .glassCard()
    }

    @ViewBuilder
    private func adminHistory(_ asset: Asset) -> some View {
        let history = store.bookings(forAsset: asset.id)
        let issues = store.issues(forAsset: asset.id)

        VStack(alignment: .leading, spacing: 10) {
            SectionHeader(title: "Usage History", systemImage: "clock.arrow.circlepath")
            if history.isEmpty {
                Text("No usage recorded yet.").font(.subheadline).foregroundStyle(.secondary)
            } else {
                ForEach(history) { booking in
                    VStack(alignment: .leading, spacing: 2) {
                        Text(store.userName(id: booking.userID)).font(.subheadline.weight(.semibold))
                        Text(Formatters.range(from: booking.startDate, to: booking.endDate))
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
        }
        .glassCard()

        VStack(alignment: .leading, spacing: 10) {
            SectionHeader(title: "Reported Issues", systemImage: "exclamationmark.bubble")
            if issues.isEmpty {
                Text("No issues reported.").font(.subheadline).foregroundStyle(.secondary)
            } else {
                ForEach(issues) { issue in
                    VStack(alignment: .leading, spacing: 4) {
                        HStack {
                            SeverityBadge(severity: issue.severity)
                            IssueStatusBadge(status: issue.status)
                        }
                        Text(issue.summary).font(.subheadline)
                        Text("\(store.userName(id: issue.userID)) • \(Formatters.dateTime(issue.reportedAt))")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
        }
        .glassCard()
    }
}
