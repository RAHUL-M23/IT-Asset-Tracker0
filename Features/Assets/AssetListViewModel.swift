import Foundation

/// Search + filter state shared by the user catalog and the admin asset list.
final class AssetListViewModel: ObservableObject {
    @Published var searchText = ""
    @Published var statusFilter: AssetStatus?
    @Published var categoryFilter: AssetCategory?

    func filteredAssets(_ assets: [Asset]) -> [Asset] {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        return assets
            .filter { asset in
                let statusMatches = statusFilter == nil || asset.status == statusFilter
                let categoryMatches = categoryFilter == nil || asset.category == categoryFilter
                let queryMatches = query.isEmpty
                    || asset.name.lowercased().contains(query)
                    || asset.tag.lowercased().contains(query)
                    || asset.serialNumber.lowercased().contains(query)
                return statusMatches && categoryMatches && queryMatches
            }
            .sorted { $0.name < $1.name }
    }

    var hasActiveFilters: Bool {
        statusFilter != nil || categoryFilter != nil || !searchText.isEmpty
    }

    func clearFilters() {
        statusFilter = nil
        categoryFilter = nil
        searchText = ""
    }
}
