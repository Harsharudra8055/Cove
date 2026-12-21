import Foundation

protocol CustomerService: Sendable {
    func fetch() async throws -> [Customer]
}

struct UsersAPI: CustomerService {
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
        let users = try JSONDecoder().decode([Customer].self, from: data)
        guard Set(users.map(\.id)).count == users.count else {
            throw URLError(.cannotParseResponse)
        }
        return users.sorted { $0.id < $1.id }
    }
}

enum AppServices {
    static var customers: any CustomerService {
        #if DEBUG
        if ProcessInfo.processInfo.arguments.contains("-fixtureUsers") { return FixtureUsers() }
        #endif
        return UsersAPI()
    }
}

#if DEBUG
private struct FixtureUsers: CustomerService {
    func fetch() async throws -> [Customer] {
        [Customer(id: 1, name: "Alex Lee", username: "Alex", email: "alex@example.org"),
         Customer(id: 10, name: "Sam Jones", username: "Sam.Jones", email: "sam@example.org")]
    }
}
#endif
