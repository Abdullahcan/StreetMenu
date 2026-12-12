import Foundation

enum MenuCategory: String, Codable, CaseIterable, Identifiable, Sendable {
    case burgers, wraps, sides, drinks

    var id: String { rawValue }

    var title: String {
        switch self {
        case .burgers: "Burgers"
        case .wraps: "Wraps"
        case .sides: "Sides"
        case .drinks: "Drinks"
        }
    }

    var symbol: String {
        switch self {
        case .burgers: "takeoutbag.and.cup.and.straw"
        case .wraps: "fork.knife"
        case .sides: "carrot"
        case .drinks: "cup.and.saucer"
        }
    }
}

struct MenuItem: Codable, Identifiable, Hashable, Sendable {
    let id: String
    let name: String
    let detail: String
    let category: MenuCategory
    /// Price stored in minor units (kuruş) to avoid floating-point rounding issues.
    let priceInCents: Int
    let isAvailable: Bool
}

extension Int {
    /// Formats a minor-unit amount as Turkish lira, e.g. 18950 -> "₺189,50".
    var formattedAsLira: String {
        let amount = Decimal(self) / 100
        return amount.formatted(.currency(code: "TRY").locale(Locale(identifier: "tr_TR")))
    }
}
