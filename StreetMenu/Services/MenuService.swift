import Foundation

protocol MenuService: Sendable {
    func fetchMenu() async throws -> [MenuItem]
}

enum MenuServiceError: LocalizedError, Equatable {
    case resourceMissing
    case decodingFailed

    var errorDescription: String? {
        switch self {
        case .resourceMissing: "Menu could not be found."
        case .decodingFailed: "Menu data is corrupted."
        }
    }
}

/// Loads the menu from a bundled JSON file, simulating network latency.
struct BundledMenuService: MenuService {
    var bundle: Bundle = .main
    var resourceName = "menu"
    var latency: Duration = .milliseconds(400)

    func fetchMenu() async throws -> [MenuItem] {
        try await Task.sleep(for: latency)
        guard let url = bundle.url(forResource: resourceName, withExtension: "json") else {
            throw MenuServiceError.resourceMissing
        }
        do {
            let data = try Data(contentsOf: url)
            return try JSONDecoder().decode([MenuItem].self, from: data)
        } catch {
            throw MenuServiceError.decodingFailed
        }
    }
}
