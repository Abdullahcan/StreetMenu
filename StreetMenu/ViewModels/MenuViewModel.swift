import Foundation
import Observation

@MainActor
@Observable
final class MenuViewModel {
    enum State: Equatable {
        case idle
        case loading
        case loaded
        case failed(String)
    }

    private let service: MenuService
    private(set) var state: State = .idle
    private(set) var items: [MenuItem] = []

    var searchText = ""
    var selectedCategory: MenuCategory?

    init(service: MenuService) {
        self.service = service
    }

    /// Items filtered by category and search text, grouped by category in menu order.
    var sections: [(category: MenuCategory, items: [MenuItem])] {
        let query = searchText.trimmingCharacters(in: .whitespaces)
        let filtered = items.filter { item in
            (selectedCategory == nil || item.category == selectedCategory)
                && (query.isEmpty || item.name.localizedCaseInsensitiveContains(query))
        }
        return MenuCategory.allCases.compactMap { category in
            let matches = filtered.filter { $0.category == category }
            return matches.isEmpty ? nil : (category, matches)
        }
    }

    func load() async {
        guard state != .loading else { return }
        state = .loading
        do {
            items = try await service.fetchMenu()
            state = .loaded
        } catch {
            state = .failed(error.localizedDescription)
        }
    }
}
