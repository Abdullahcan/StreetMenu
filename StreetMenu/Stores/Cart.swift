import Foundation
import Observation

struct CartLine: Identifiable, Equatable, Sendable {
    let item: MenuItem
    var quantity: Int

    var id: String { item.id }
    var totalInCents: Int { item.priceInCents * quantity }
}

/// Shared cart state. Business rules live here so they can be unit tested without UI.
@MainActor
@Observable
final class Cart {
    static let maxQuantityPerItem = 10
    /// Orders at or above this subtotal get free delivery.
    static let freeDeliveryThreshold = 40000
    static let deliveryFee = 2900

    private(set) var lines: [CartLine] = []

    var itemCount: Int { lines.reduce(0) { $0 + $1.quantity } }
    var subtotalInCents: Int { lines.reduce(0) { $0 + $1.totalInCents } }
    var isEmpty: Bool { lines.isEmpty }

    var deliveryFeeInCents: Int {
        guard !isEmpty else { return 0 }
        return subtotalInCents >= Self.freeDeliveryThreshold ? 0 : Self.deliveryFee
    }

    var totalInCents: Int { subtotalInCents + deliveryFeeInCents }

    func quantity(of item: MenuItem) -> Int {
        lines.first { $0.id == item.id }?.quantity ?? 0
    }

    func add(_ item: MenuItem) {
        guard item.isAvailable else { return }
        if let index = lines.firstIndex(where: { $0.id == item.id }) {
            lines[index].quantity = min(lines[index].quantity + 1, Self.maxQuantityPerItem)
        } else {
            lines.append(CartLine(item: item, quantity: 1))
        }
    }

    func remove(_ item: MenuItem) {
        guard let index = lines.firstIndex(where: { $0.id == item.id }) else { return }
        if lines[index].quantity > 1 {
            lines[index].quantity -= 1
        } else {
            lines.remove(at: index)
        }
    }

    func clear() {
        lines.removeAll()
    }
}
