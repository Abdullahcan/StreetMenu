import SwiftUI

struct CartView: View {
    @Environment(Cart.self) private var cart
    @State private var showConfirmation = false

    var body: some View {
        NavigationStack {
            Group {
                if cart.isEmpty {
                    ContentUnavailableView("Your cart is empty",
                                           systemImage: "bag",
                                           description: Text("Add something tasty from the menu."))
                } else {
                    List {
                        Section {
                            ForEach(cart.lines) { line in
                                HStack {
                                    VStack(alignment: .leading) {
                                        Text(line.item.name).font(.headline)
                                        Text(line.totalInCents.formattedAsLira)
                                            .foregroundStyle(.secondary)
                                    }
                                    Spacer()
                                    QuantityStepper(item: line.item)
                                }
                            }
                        }
                        Section {
                            summaryRow("Subtotal", cart.subtotalInCents)
                            summaryRow("Delivery",
                                       cart.deliveryFeeInCents,
                                       note: cart.deliveryFeeInCents == 0 ? "Free" : nil)
                            summaryRow("Total", cart.totalInCents).bold()
                        } footer: {
                            if cart.deliveryFeeInCents > 0 {
                                let remaining = Cart.freeDeliveryThreshold - cart.subtotalInCents
                                Text("Add \(remaining.formattedAsLira) more for free delivery.")
                            }
                        }
                    }
                    .safeAreaInset(edge: .bottom) {
                        Button("Place order · \(cart.totalInCents.formattedAsLira)") {
                            showConfirmation = true
                        }
                        .buttonStyle(.borderedProminent)
                        .controlSize(.large)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(.bar)
                    }
                }
            }
            .navigationTitle("Cart")
            .toolbar {
                if !cart.isEmpty {
                    Button("Clear", role: .destructive) { cart.clear() }
                }
            }
            .alert("Order placed!", isPresented: $showConfirmation) {
                Button("OK") { cart.clear() }
            } message: {
                Text("This is a demo — no real order was sent.")
            }
        }
    }

    private func summaryRow(_ title: String, _ cents: Int, note: String? = nil) -> some View {
        HStack {
            Text(title)
            Spacer()
            Text(note ?? cents.formattedAsLira)
        }
    }
}
