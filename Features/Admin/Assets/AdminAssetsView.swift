import SwiftUI

/// Admin overview of all equipment, who is using / maintaining each item, plus "Add Equipment".
struct AdminAssetsView: View {
    @EnvironmentObject private var store: DataStore
    @StateObject private var viewModel = AssetListViewModel()
    @State private var showAddSheet = false

    private let columns = [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)]

    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVStack(spacing: 12) {
                    summaryGrid
                    AssetFilterBar(status: $viewModel.statusFilter, category: $viewModel.categoryFilter)

                    let items = viewModel.filteredAssets(store.assets)
                    if items.isEmpty {
                        EmptyStateView(icon: "magnifyingglass", title: "No equipment found",
                                       message: "Try a different search or clear the filters.")
                    } else {
                        ForEach(items) { asset in
                            NavigationLink(value: asset.id) {
                                AssetCardView(asset: asset,
                                              subtitle: holderText(for: asset),
                                              isFlagged: store.isFlagged(assetID: asset.id))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                .padding(.horizontal)
                .padding(.bottom, 24)
            }
            .background(AppBackground())
            .navigationTitle("All Equipment")
            .searchable(text: $viewModel.searchText, prompt: "Search name, tag or serial")
            .navigationDestination(for: UUID.self) { id in
                AssetDetailView(assetID: id)
            }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showAddSheet = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                    }
                    .accessibilityLabel("Add new equipment")
                }
            }
            .sheet(isPresented: $showAddSheet) {
                AddEquipmentView()
            }
        }
    }

    private var summaryGrid: some View {
        LazyVGrid(columns: columns, spacing: 12) {
            SummaryCard(title: "Total Assets", value: "\(store.assets.count)", icon: "shippingbox.fill", tint: Theme.blue)
            SummaryCard(title: "Available", value: "\(store.count(for: .available))", icon: "checkmark.circle.fill", tint: Theme.emerald)
            SummaryCard(title: "In Use", value: "\(store.count(for: .inUse))", icon: "person.fill.checkmark", tint: Theme.blue)
            SummaryCard(title: "Under Repair", value: "\(store.count(for: .underRepair))", icon: "wrench.and.screwdriver.fill", tint: Theme.amber)
        }
    }

    private func holderText(for asset: Asset) -> String? {
        switch asset.status {
        case .inUse:
            return "Used by \(store.userName(id: asset.currentUserID))"
        case .underRepair:
            return "Maintained by \(asset.currentTechnician ?? "Unassigned")"
        case .available:
            return nil
        }
    }
}
