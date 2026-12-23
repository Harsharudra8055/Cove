import Foundation

struct UsersAPI: CustomerRepository {
    func fetch() async throws -> [Customer] {
        let url = URL(string: "https://jsonplaceholder.typicode.com/users")!
        let request = URLRequest(url: url, cachePolicy: .reloadIgnoringLocalCacheData,
                                 timeoutInterval: 15)
        let (data, response) = try await URLSession.shared.data(for: request)
        return try Self.decode(data, status: (response as? HTTPURLResponse)?.statusCode)
    }

    static func decode(_ data: Data, status: Int?) throws -> [Customer] {
        guard let status, (200..<300).contains(status) else {
            throw URLError(.badServerResponse)
        }
        return try JSONDecoder().decode([UserResponse].self, from: data).map {
            Customer(id: $0.id, name: $0.name, username: $0.username, email: $0.email)
        }
    }
}

private struct UserResponse: Decodable {
    let id: Int
    let name: String
    let username: String
    let email: String
}
