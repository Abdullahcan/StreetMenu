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
            MenuView(viewModel: MenuViewModel(service: BundledMenuService()))
                .tabItem { Label("Menu", systemImage: "list.bullet") }
            CartView()
                .tabItem { Label("Cart", systemImage: "bag") }
                .badge(cart.itemCount)
        }
        .tint(.orange)
    }
}
