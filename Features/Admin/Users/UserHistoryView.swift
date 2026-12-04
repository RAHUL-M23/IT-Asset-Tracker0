import SwiftUI

/// Complete usage log of one user: every asset used since the beginning plus issues raised.
struct UserHistoryView: View {
    let userID: UUID
    @EnvironmentObject private var store: DataStore

    var body: some View {
        Group {
            if let user = store.user(id: userID) {
                content(for: user)
            } else {
                EmptyStateView(icon: "person.slash", title: "User not found",
                               message: "This user is no longer registered.")
            }
        }
        .background(AppBackground())
        .navigationTitle("User History")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func content(for user: AppUser) -> some View {
        let bookings = store.bookings(forUser: user.id)
        let issues = store.issues(forUser: user.id)
        let activeCount = bookings.filter { $0.isActive }.count

        return ScrollView {
            VStack(spacing: 16) {
                VStack(spacing: 8) {
                    AvatarView(initials: user.initials, size: 72)
                    Text(user.name).font(.title3.bold())
                    Text("\(user.department) • \(user.email)")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                    Text("Member since \(Formatters.date(user.joinedDate))")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity)
                .glassCard()

                HStack(spacing: 12) {
                    SummaryCard(title: "Total Bookings", value: "\(bookings.count)", icon: "calendar", tint: Theme.blue)
                    SummaryCard(title: "Using Now", value: "\(activeCount)", icon: "bolt.fill", tint: Theme.emerald)
                    SummaryCard(title: "Issues Raised", value: "\(issues.count)", icon: "flag.fill", tint: Theme.danger)
                }

                VStack(alignment: .leading, spacing: 12) {
                    SectionHeader(title: "Equipment History", systemImage: "clock.arrow.circlepath")
                    if bookings.isEmpty {
                        Text("This user has not used any equipment yet.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    } else {
                        ForEach(bookings) { booking in
                            bookingRow(booking)
                            if booking.id != bookings.last?.id { Divider() }
                        }
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .glassCard()

                VStack(alignment: .leading, spacing: 12) {
                    SectionHeader(title: "Issues Raised", systemImage: "exclamationmark.bubble")
                    if issues.isEmpty {
                        Text("No issues raised by this user.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    } else {
                        ForEach(issues) { issue in
                            issueRow(issue)
                            if issue.id != issues.last?.id { Divider() }
                        }
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .glassCard()
            }
            .padding()
        }
    }

    private func bookingRow(_ booking: BookingRecord) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(store.assetName(id: booking.assetID)).font(.subheadline.weight(.semibold))
                Spacer()
                Pill(text: booking.isActive ? "Active" : "Returned",
                     color: booking.isActive ? Theme.blue : Color.gray)
            }
            Text(Formatters.range(from: booking.startDate, to: booking.endDate))
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }

    private func issueRow(_ issue: IssueReport) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(store.assetName(id: issue.assetID)).font(.subheadline.weight(.semibold))
                Spacer()
                IssueStatusBadge(status: issue.status)
            }
            Text(issue.summary).font(.footnote)
            HStack {
                SeverityBadge(severity: issue.severity)
                Text(Formatters.dateTime(issue.reportedAt))
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
    }
}
