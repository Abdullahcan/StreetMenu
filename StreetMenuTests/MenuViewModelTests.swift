import Foundation
import Testing
@testable import StreetMenu

struct StubMenuService: MenuService {
    var result: Result<[MenuItem], MenuServiceError>

    func fetchMenu() async throws -> [MenuItem] {
        try result.get()
    }
}

@MainActor
struct MenuViewModelTests {
    let items: [MenuItem] = [
        .fixture(id: "b1", name: "Classic Burger", category: .burgers, price: 100),
        .fixture(id: "b2", name: "BBQ Burger", category: .burgers, price: 200),
        .fixture(id: "d1", name: "Lemonade", category: .drinks, price: 50),
    ]

    @Test func loadSuccessPopulatesSections() async {
        let viewModel = MenuViewModel(service: StubMenuService(result: .success(items)))
        await viewModel.load()
        #expect(viewModel.state == .loaded)
        #expect(viewModel.sections.map(\.category) == [.burgers, .drinks])
    }

    @Test func loadFailureExposesMessage() async {
        let viewModel = MenuViewModel(service: StubMenuService(result: .failure(.decodingFailed)))
        await viewModel.load()
        #expect(viewModel.state == .failed(MenuServiceError.decodingFailed.localizedDescription))
        #expect(viewModel.sections.isEmpty)
    }

    @Test func searchIsCaseInsensitiveAndTrimmed() async {
        let viewModel = MenuViewModel(service: StubMenuService(result: .success(items)))
        await viewModel.load()
        viewModel.searchText = "  burger "
        #expect(viewModel.sections.count == 1)
        #expect(viewModel.sections.first?.items.count == 2)
    }

    @Test func categoryFilterCombinesWithSearch() async {
        let viewModel = MenuViewModel(service: StubMenuService(result: .success(items)))
        await viewModel.load()
        viewModel.selectedCategory = .drinks
        viewModel.searchText = "burger"
        #expect(viewModel.sections.isEmpty)
        viewModel.searchText = ""
        #expect(viewModel.sections.first?.items.map(\.id) == ["d1"])
    }

    @Test func bundledMenuDecodes() async throws {
        let service = BundledMenuService(bundle: Bundle(for: Cart.self), latency: .zero)
        let menu = try await service.fetchMenu()
        #expect(!menu.isEmpty)
        #expect(Set(menu.map(\.id)).count == menu.count, "Menu ids must be unique")
    }

    @Test func missingResourceThrows() async {
        let service = BundledMenuService(bundle: Bundle(for: Cart.self), resourceName: "nope", latency: .zero)
        await #expect(throws: MenuServiceError.resourceMissing) {
            try await service.fetchMenu()
        }
    }

    @Test func liraFormatting() {
        #expect(18950.formattedAsLira.contains("189,50"))
    }
}

extension MenuItem {
    static func fixture(id: String,
                        name: String = "Item",
                        category: MenuCategory,
                        price: Int,
                        isAvailable: Bool = true) -> MenuItem {
        MenuItem(id: id, name: name, detail: "", category: category,
                 priceInCents: price, isAvailable: isAvailable)
    }
}
