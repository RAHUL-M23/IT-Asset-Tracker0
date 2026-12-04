import SwiftUI

/// Employee view: browse every piece of equipment, search, filter and open details.
struct UserCatalogView: View {
    @EnvironmentObject private var store: DataStore
    @StateObject private var viewModel = AssetListViewModel()

    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVStack(spacing: 12) {
                    AssetFilterBar(status: $viewModel.statusFilter, category: $viewModel.categoryFilter)

                    let items = viewModel.filteredAssets(store.assets)
                    if items.isEmpty {
                        EmptyStateView(icon: "magnifyingglass", title: "No equipment found",
                                       message: "Try a different search or clear the filters.")
                    } else {
                        ForEach(items) { asset in
                            NavigationLink(value: asset.id) {
                                AssetCardView(asset: asset)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                .padding(.horizontal)
                .padding(.bottom, 24)
            }
            .background(AppBackground())
            .navigationTitle("Equipment Catalog")
            .searchable(text: $viewModel.searchText, prompt: "Search name, tag or serial")
            .navigationDestination(for: UUID.self) { id in
                AssetDetailView(assetID: id)
            }
        }
    }
}
