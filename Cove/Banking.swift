import Foundation
import Observation

enum DemoLogin {
    static let username = "testuser"
    static let password = "Password123"
}

enum LoginError: LocalizedError, Equatable {
    case missingUsername, missingPassword, invalidCredentials

    var errorDescription: String? {
        switch self {
        case .missingUsername: "Enter your username."
        case .missingPassword: "Enter your password."
        case .invalidCredentials: "Incorrect username or password. Use the demo login below."
        }
    }

    static func validate(username: String, password: String) -> Self? {
        let name = username.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !name.isEmpty else { return .missingUsername }
        guard !password.isEmpty else { return .missingPassword }
        return name == DemoLogin.username && password == DemoLogin.password ? nil : .invalidCredentials
    }
}

struct Account: Identifiable {
    let type: String
    let suffix: String
    let balance: Decimal
    let symbol: String
    var id: String { suffix }
    var amount: String {
        balance.formatted(.currency(code: "INR").locale(Locale(identifier: "en_IN")))
    }

    static let samples = [
        Account(type: "Current Account", suffix: "1234", balance: 5250, symbol: "banknote"),
        Account(type: "Savings Account", suffix: "5678", balance: 12750, symbol: "leaf"),
        Account(type: "Credit Card", suffix: "9012", balance: 1200, symbol: "creditcard")
    ]
}

struct Customer: Decodable, Equatable, Sendable {
    let name: String
    let username: String
    let email: String
}

protocol CustomerService: Sendable {
    func fetch() async throws -> Customer
}

struct UsersAPI: CustomerService {
    func fetch() async throws -> Customer {
        let url = URL(string: "https://jsonplaceholder.typicode.com/users")!
        let (data, response) = try await URLSession.shared.data(from: url)
        guard let http = response as? HTTPURLResponse,
              (200..<300).contains(http.statusCode) else {
            throw URLError(.badServerResponse)
        }
        guard let first = try JSONDecoder().decode([Customer].self, from: data).first else {
            throw URLError(.zeroByteResource)
        }
        return first
    }
}

@MainActor @Observable
final class CustomerModel {
    enum State: Equatable {
        case idle, loading, loaded(Customer), failed
    }

    private(set) var state = State.idle
    private let service: any CustomerService

    init(service: any CustomerService) {
        self.service = service
    }

    func load(refresh: Bool = false) async {
        guard state != .loading, refresh || state == .idle else { return }
        state = .loading
        do {
            let customer = try await service.fetch()
            state = .loaded(customer)
        } catch {
            state = Task.isCancelled ? .idle : .failed
        }
    }
}
