import Testing
@testable import StreetMenu

@MainActor
struct CartTests {
    let burger = MenuItem.fixture(id: "b1", category: .burgers, price: 18950)
    let fries = MenuItem.fixture(id: "s1", category: .sides, price: 6500)
    let soldOut = MenuItem.fixture(id: "x", category: .sides, price: 1000, isAvailable: false)

    @Test func emptyCartHasNoTotals() {
        let cart = Cart()
        #expect(cart.isEmpty)
        #expect(cart.itemCount == 0)
        #expect(cart.deliveryFeeInCents == 0)
        #expect(cart.totalInCents == 0)
    }

    @Test func addingSameItemIncrementsQuantity() {
        let cart = Cart()
        cart.add(burger)
        cart.add(burger)
        cart.add(fries)
        #expect(cart.lines.count == 2)
        #expect(cart.quantity(of: burger) == 2)
        #expect(cart.itemCount == 3)
        #expect(cart.subtotalInCents == 18950 * 2 + 6500)
    }

    @Test func soldOutItemsCannotBeAdded() {
        let cart = Cart()
        cart.add(soldOut)
        #expect(cart.isEmpty)
    }

    @Test func quantityIsCappedPerItem() {
        let cart = Cart()
        for _ in 0..<(Cart.maxQuantityPerItem + 5) { cart.add(fries) }
        #expect(cart.quantity(of: fries) == Cart.maxQuantityPerItem)
    }

    @Test func removingLastUnitRemovesLine() {
        let cart = Cart()
        cart.add(fries)
        cart.add(fries)
        cart.remove(fries)
        #expect(cart.quantity(of: fries) == 1)
        cart.remove(fries)
        #expect(cart.isEmpty)
        cart.remove(fries) // no-op on missing item
        #expect(cart.isEmpty)
    }

    @Test func deliveryFeeAppliesBelowThreshold() {
        let cart = Cart()
        cart.add(burger)
        #expect(cart.deliveryFeeInCents == Cart.deliveryFee)
        #expect(cart.totalInCents == 18950 + Cart.deliveryFee)
    }

    @Test func deliveryIsFreeAtThreshold() {
        let cart = Cart()
        let item = MenuItem.fixture(id: "big", category: .burgers, price: Cart.freeDeliveryThreshold)
        cart.add(item)
        #expect(cart.deliveryFeeInCents == 0)
        #expect(cart.totalInCents == Cart.freeDeliveryThreshold)
    }

    @Test func clearEmptiesCart() {
        let cart = Cart()
        cart.add(burger)
        cart.clear()
        #expect(cart.isEmpty)
    }
}
