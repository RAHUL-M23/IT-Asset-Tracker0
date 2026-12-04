import SwiftUI

/// Card shown in asset lists (catalog + admin overview).
struct AssetCardView: View {
    let asset: Asset
    var subtitle: String?
    var isFlagged = false

    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(Theme.emerald.opacity(0.15))
                Image(systemName: asset.category.icon)
                    .font(.title2)
                    .foregroundStyle(Theme.accentGradient)
            }
            .frame(width: 52, height: 52)

            VStack(alignment: .leading, spacing: 5) {
                Text(asset.name)
                    .font(.headline)
                    .lineLimit(1)
                Text("\(asset.tag) • \(asset.category.rawValue)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                if let subtitle {
                    Label(subtitle, systemImage: "person.fill")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
                HStack(spacing: 6) {
                    StatusBadge(status: asset.status)
                    if isFlagged {
                        Pill(text: "Issue reported", color: Theme.danger, icon: "flag.fill")
                    }
                }
            }
            Spacer(minLength: 0)
            Image(systemName: "chevron.right")
                .font(.footnote.weight(.semibold))
                .foregroundStyle(.tertiary)
        }
        .glassCard(padding: 14)
        .contentShape(Rectangle())
    }
}

/// Horizontal status + category filter chips.
struct AssetFilterBar: View {
    @Binding var status: AssetStatus?
    @Binding var category: AssetCategory?

    var body: some View {
        VStack(spacing: 8) {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    FilterChip(title: "All Status", isSelected: status == nil) { status = nil }
                    ForEach(AssetStatus.allCases) { item in
                        FilterChip(title: item.rawValue, isSelected: status == item) { status = item }
                    }
                }
            }
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    FilterChip(title: "All Categories", isSelected: category == nil) { category = nil }
                    ForEach(AssetCategory.allCases) { item in
                        FilterChip(title: item.rawValue, isSelected: category == item) { category = item }
                    }
                }
            }
        }
    }
}
