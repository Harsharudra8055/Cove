import Foundation

public protocol CustomerRepository: Sendable {
    func fetch() async throws -> [Customer]
}

public struct LoadCustomers: Sendable {
    public enum Failure: Error { case emptyDirectory, duplicateID }
    private let repository: any CustomerRepository

    public init(repository: any CustomerRepository) {
        self.repository = repository
    }

    public func callAsFunction() async throws -> [Customer] {
        let users = try await repository.fetch()
        guard !users.isEmpty else { throw Failure.emptyDirectory }
        guard Set(users.map(\.id)).count == users.count else { throw Failure.duplicateID }
        return users.sorted { $0.id < $1.id }
    }
}

public enum LoginError: Error, Equatable {
    case missingUsername, missingPassword, invalidCredentials, loading, unavailable
}

public struct SignIn {
    public enum Directory {
        case pending, unavailable, ready([Customer])
    }

    public let demoPassword: String

    public init(demoPassword: String) {
        self.demoPassword = demoPassword
    }

    public func callAsFunction(username: String, password: String, directory: Directory) throws(LoginError) -> Customer.ID {
        let input = username.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !input.isEmpty else { throw .missingUsername }
        guard !password.isEmpty else { throw .missingPassword }
        guard password == demoPassword else { throw .invalidCredentials }

        // The original mock account remains available during a directory outage.
        if input == "testuser" { return 1 }
        switch directory {
        case .pending: throw .loading
        case .unavailable: throw .unavailable
        case .ready(let users):
            guard let user = users.first(where: {
                String($0.id) == input || $0.username.lowercased() == input
            }) else { throw .invalidCredentials }
            return user.id
        }
    }
}
