import SwiftUI

@main
struct StreetMenuApp: App {
    @State private var cart = Cart()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(cart)
        }
    }
}

struct RootView: View {
    @Environment(Cart.self) private var cart

    var body: some View {
        TabView {
            Tab("Menu", systemImage: "list.bullet") {
                MenuView(viewModel: MenuViewModel(service: BundledMenuService()))
            }
            Tab("Cart", systemImage: "bag") {
                CartView()
            }
            .badge(cart.itemCount)
        }
        .tint(.orange)
    }
}
