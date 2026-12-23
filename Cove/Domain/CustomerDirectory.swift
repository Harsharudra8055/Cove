import Foundation

protocol CustomerRepository: Sendable {
    func fetch() async throws -> [Customer]
}

struct LoadCustomers: Sendable {
    enum Failure: Error { case emptyDirectory, duplicateID }
    let repository: any CustomerRepository

    func callAsFunction() async throws -> [Customer] {
        let users = try await repository.fetch()
        guard !users.isEmpty else { throw Failure.emptyDirectory }
        guard Set(users.map(\.id)).count == users.count else { throw Failure.duplicateID }
        return users.sorted { $0.id < $1.id }
    }
}

enum LoginError: Error, Equatable {
    case missingUsername, missingPassword, invalidCredentials, loading, unavailable
}

struct SignIn {
    enum Directory {
        case pending, unavailable, ready([Customer])
    }

    let demoPassword: String

    func callAsFunction(username: String, password: String, directory: Directory) throws(LoginError) -> Customer.ID {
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
