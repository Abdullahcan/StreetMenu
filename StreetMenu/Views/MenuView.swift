import SwiftUI

struct MenuView: View {
    @State var viewModel: MenuViewModel

    var body: some View {
        NavigationStack {
            content
                .navigationTitle("StreetMenu")
                .searchable(text: $viewModel.searchText, prompt: "Search the menu")
                .task { if viewModel.state == .idle { await viewModel.load() } }
                .refreshable { await viewModel.load() }
                .navigationDestination(for: MenuItem.self) { MenuItemDetailView(item: $0) }
        }
    }

    @ViewBuilder
    private var content: some View {
        switch viewModel.state {
        case .idle, .loading:
            ProgressView("Loading menu…")
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        case .failed(let message):
            ContentUnavailableView {
                Label("Couldn't load menu", systemImage: "wifi.exclamationmark")
            } description: {
                Text(message)
            } actions: {
                Button("Try again") { Task { await viewModel.load() } }
                    .buttonStyle(.borderedProminent)
            }
        case .loaded:
            List {
                Section {
                    categoryPicker
                        .listRowInsets(EdgeInsets())
                        .listRowBackground(Color.clear)
                }
                if viewModel.sections.isEmpty {
                    ContentUnavailableView.search(text: viewModel.searchText)
                        .listRowBackground(Color.clear)
                }
                ForEach(viewModel.sections, id: \.category) { section in
                    Section(section.category.title) {
                        ForEach(section.items) { item in
                            NavigationLink(value: item) { MenuRow(item: item) }
                        }
                    }
                }
            }
            .listStyle(.insetGrouped)
        }
    }

    private var categoryPicker: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                CategoryChip(title: "All", symbol: "square.grid.2x2",
                             isSelected: viewModel.selectedCategory == nil) {
                    viewModel.selectedCategory = nil
                }
                ForEach(MenuCategory.allCases) { category in
                    CategoryChip(title: category.title, symbol: category.symbol,
                                 isSelected: viewModel.selectedCategory == category) {
                        viewModel.selectedCategory = category
                    }
                }
            }
            .padding(.horizontal)
            .padding(.vertical, 4)
        }
    }
}

private struct CategoryChip: View {
    let title: String
    let symbol: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Image(systemName: symbol)
                Text(title)
            }
                .font(.subheadline.weight(.semibold))
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(isSelected ? Color.orange : Color(.secondarySystemGroupedBackground), in: .capsule)
                .foregroundStyle(isSelected ? .white : .primary)
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

private struct MenuRow: View {
    @Environment(Cart.self) private var cart
    let item: MenuItem

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: item.category.symbol)
                .font(.title3)
                .frame(width: 44, height: 44)
                .background(Color.orange.opacity(0.15), in: .rect(cornerRadius: 10))
                .foregroundStyle(.orange)
            VStack(alignment: .leading, spacing: 2) {
                Text(item.name).font(.headline)
                Text(item.isAvailable ? item.priceInCents.formattedAsLira : "Sold out")
                    .font(.subheadline)
                    .foregroundStyle(item.isAvailable ? Color.secondary : Color.red)
            }
            Spacer()
            if cart.quantity(of: item) > 0 {
                Text("×\(cart.quantity(of: item))")
                    .font(.subheadline.bold())
                    .foregroundStyle(.orange)
            }
        }
        .opacity(item.isAvailable ? 1 : 0.5)
    }
}
