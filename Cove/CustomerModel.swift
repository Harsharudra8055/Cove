import Foundation
import Observation

enum LoginError: LocalizedError, Equatable {
    case missingUsername, missingPassword, invalidCredentials, loading, unavailable

    var errorDescription: String? {
        switch self {
        case .missingUsername: "Enter your username or ID."
        case .missingPassword: "Enter your password."
        case .invalidCredentials: "Incorrect username or password. Try choosing a demo user."
        case .loading: "Demo users are loading. Try again in a moment."
        case .unavailable: "Retry loading demo users or sign in as testuser."
        }
    }
}

enum LoadState<Value: Equatable>: Equatable {
    case idle, loading, loaded(Value), failed
}

@MainActor @Observable
final class CustomerModel {
    static let demoPassword = "Password123"
    private(set) var directory: LoadState<[Customer]> = .idle
    private(set) var customerID: Int?
    private let service: any CustomerService

    init(service: any CustomerService) {
        self.service = service
    }

    // Match the selected ID on every refresh, even when response order changes.
    var profile: LoadState<Customer> {
        guard let customerID else { return .idle }
        switch directory {
        case .idle: return .idle
        case .loading: return .loading
        case .failed: return .failed
        case .loaded(let users):
            guard let user = users.first(where: { $0.id == customerID }) else { return .failed }
            return .loaded(user)
        }
    }

    func login(username: String, password: String) -> LoginError? {
        let input = username.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !input.isEmpty else { return .missingUsername }
        guard !password.isEmpty else { return .missingPassword }
        guard password == Self.demoPassword else { return .invalidCredentials }

        // The original mock account remains usable during an outage.
        if input == "testuser" {
            customerID = 1
            return nil
        }
        switch directory {
        case .idle, .loading: return .loading
        case .failed: return .unavailable
        case .loaded(let users):
            guard let user = users.first(where: {
                String($0.id) == input || $0.username.lowercased() == input
            }) else { return .invalidCredentials }
            customerID = user.id
            return nil
        }
    }

    func logout() {
        customerID = nil
    }

    func load(refresh: Bool = false) async {
        guard directory != .loading, refresh || directory == .idle else { return }
        let previous = directory
        directory = .loading
        do {
            let users = try await service.fetch()
            try Task.checkCancellation()
            directory = users.isEmpty ? .failed : .loaded(users)
        } catch {
            directory = Task.isCancelled ? previous : .failed
        }
    }
}
