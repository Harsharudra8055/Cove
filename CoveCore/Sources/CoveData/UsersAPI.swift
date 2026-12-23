import CoveDomain
import Foundation

public struct UsersAPI: CustomerRepository {
    public typealias Transport = @Sendable (URLRequest) async throws -> (Data, URLResponse)
    private let transport: Transport

    public init(transport: @escaping Transport = { try await URLSession.shared.data(for: $0) }) {
        self.transport = transport
    }

    public func fetch() async throws -> [Customer] {
        guard let url = URL(string: "https://jsonplaceholder.typicode.com/users") else {
            throw URLError(.badURL)
        }
        var request = URLRequest(url: url, cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: 15)
        request.httpMethod = "GET"
        let (data, response) = try await transport(request)
        guard let http = response as? HTTPURLResponse, (200..<300).contains(http.statusCode) else {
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
