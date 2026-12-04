import SwiftUI

/// Small capsule label.
struct Pill: View {
    let text: String
    let color: Color
    var icon: String?

    var body: some View {
        HStack(spacing: 4) {
            if let icon {
                Image(systemName: icon)
            }
            Text(text)
        }
        .font(.caption2.weight(.semibold))
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .foregroundStyle(color)
        .background(color.opacity(0.16), in: Capsule())
    }
}

struct StatusBadge: View {
    let status: AssetStatus

    var body: some View {
        Pill(text: status.rawValue, color: status.color, icon: status.icon)
    }
}

struct SeverityBadge: View {
    let severity: IssueSeverity

    var body: some View {
        Pill(text: severity.title, color: severity.color, icon: "flame.fill")
    }
}

struct IssueStatusBadge: View {
    let status: IssueStatus

    var body: some View {
        Pill(text: status.title, color: status.color, icon: status.icon)
    }
}
