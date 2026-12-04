import SwiftUI

/// Employee's own booked assets and submitted issue reports.
struct MyActivityView: View {
    @EnvironmentObject private var store: DataStore
    @EnvironmentObject private var session: SessionStore
    @StateObject private var viewModel = MyActivityViewModel()

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 12) {
                    Picker("Section", selection: $viewModel.selectedTab) {
                        ForEach(ActivityTab.allCases) { tab in
                            Text(tab.rawValue).tag(tab)
                        }
                    }
                    .pickerStyle(.segmented)

                    if let user = session.currentUser {
                        switch viewModel.selectedTab {
                        case .bookings: bookingsSection(user)
                        case .issues: issuesSection(user)
                        }
                    }
                }
                .padding()
            }
            .background(AppBackground())
            .navigationTitle("My Activity")
            .feedbackAlert($viewModel.feedback)
            .sheet(item: $viewModel.reportTarget) { asset in
                ReportIssueView(asset: asset)
            }
        }
    }

    // MARK: - Bookings

    @ViewBuilder
    private func bookingsSection(_ user: AppUser) -> some View {
        let items = store.bookings(forUser: user.id)
        if items.isEmpty {
            EmptyStateView(icon: "tray", title: "No bookings yet",
                           message: "Book equipment from the Catalog tab and it will appear here.")
        } else {
            ForEach(items) { booking in
                if let asset = store.asset(id: booking.assetID) {
                    bookingCard(booking: booking, asset: asset, user: user)
                }
            }
        }
    }

    private func bookingCard(booking: BookingRecord, asset: Asset, user: AppUser) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 12) {
                Image(systemName: asset.category.icon)
                    .font(.title3)
                    .foregroundStyle(Theme.emerald)
                    .frame(width: 36, height: 36)
                    .background(Theme.emerald.opacity(0.15), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                VStack(alignment: .leading, spacing: 2) {
                    Text(asset.name).font(.headline).lineLimit(1)
                    Text(asset.tag).font(.caption).foregroundStyle(.secondary)
                }
                Spacer()
                Pill(text: booking.isActive ? "Active" : "Returned",
                     color: booking.isActive ? Theme.blue : Color.gray,
                     icon: booking.isActive ? "bolt.fill" : "checkmark")
            }

            Label(Formatters.range(from: booking.startDate, to: booking.endDate), systemImage: "calendar")
                .font(.footnote)
                .foregroundStyle(.secondary)

            HStack(spacing: 10) {
                if booking.isActive && asset.currentUserID == user.id && asset.status == .inUse {
                    Button {
                        viewModel.returnAsset(assetID: asset.id, user: user, store: store)
                    } label: {
                        Label("Return", systemImage: "arrow.uturn.backward")
                    }
                    .buttonStyle(SecondaryButtonStyle(tint: Theme.blue))
                }
                Button {
                    viewModel.reportTarget = asset
                } label: {
                    Label("Report Issue", systemImage: "exclamationmark.bubble.fill")
                }
                .buttonStyle(SecondaryButtonStyle(tint: Theme.amber))
            }
            .font(.subheadline)
        }
        .glassCard()
    }

    // MARK: - Issues

    @ViewBuilder
    private func issuesSection(_ user: AppUser) -> some View {
        let items = store.issues(forUser: user.id)
        if items.isEmpty {
            EmptyStateView(icon: "checkmark.shield", title: "No issues reported",
                           message: "Problems you report with equipment will be tracked here.")
        } else {
            ForEach(items) { issue in
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text(store.assetName(id: issue.assetID)).font(.headline).lineLimit(1)
                        Spacer()
                        IssueStatusBadge(status: issue.status)
                    }
                    Text(issue.summary).font(.subheadline)
                    HStack {
                        SeverityBadge(severity: issue.severity)
                        Spacer()
                        Text(Formatters.dateTime(issue.reportedAt))
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .glassCard()
            }
        }
    }
}
