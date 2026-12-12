import SwiftUI

struct MenuItemDetailView: View {
    @Environment(Cart.self) private var cart
    let item: MenuItem

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Image(systemName: item.category.symbol)
                    .font(.system(size: 72))
                    .foregroundStyle(.orange)
                    .frame(maxWidth: .infinity, minHeight: 180)
                    .background(Color.orange.opacity(0.12), in: .rect(cornerRadius: 20))

                Text(item.name).font(.largeTitle.bold())
                Text(item.detail).foregroundStyle(.secondary)
                Text(item.priceInCents.formattedAsLira).font(.title2.weight(.semibold))
            }
            .padding()
        }
        .navigationBarTitleDisplayMode(.inline)
        .safeAreaInset(edge: .bottom) {
            HStack {
                if cart.quantity(of: item) > 0 {
                    QuantityStepper(item: item)
                }
                Button {
                    cart.add(item)
                } label: {
                    Text(item.isAvailable ? "Add to cart" : "Sold out")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
                .disabled(!item.isAvailable || cart.quantity(of: item) >= Cart.maxQuantityPerItem)
            }
            .padding()
            .background(.bar)
        }
    }
}

struct QuantityStepper: View {
    @Environment(Cart.self) private var cart
    let item: MenuItem

    var body: some View {
        HStack(spacing: 12) {
            Button { cart.remove(item) } label: { Image(systemName: "minus").frame(width: 16, height: 16) }
                .accessibilityLabel("Remove one \(item.name)")
            Text("\(cart.quantity(of: item))")
                .font(.headline.monospacedDigit())
                .frame(minWidth: 20)
            Button { cart.add(item) } label: { Image(systemName: "plus").frame(width: 16, height: 16) }
                .accessibilityLabel("Add one \(item.name)")
                .disabled(cart.quantity(of: item) >= Cart.maxQuantityPerItem)
        }
        .buttonStyle(.bordered)
    }
}
