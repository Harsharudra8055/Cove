import Foundation
import Observation

extension LoginError: LocalizedError {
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
final class SessionViewModel {
    private let signIn: SignIn
    private let loadCustomers: LoadCustomers
    let summary: AccountSummary
    var demoPassword: String { signIn.demoPassword }
    private(set) var directory: LoadState<[Customer]> = .idle
    private(set) var customerID: Customer.ID?

    init(signIn: SignIn, loadCustomers: LoadCustomers, getSummary: GetAccountSummary) {
        self.signIn = signIn
        self.loadCustomers = loadCustomers
        self.summary = getSummary()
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
        let available: SignIn.Directory = switch directory {
        case .idle, .loading: .pending
        case .failed: .unavailable
        case .loaded(let users): .ready(users)
        }
        do {
            customerID = try signIn(username: username, password: password, directory: available)
            return nil
        } catch {
            return error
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
            let users = try await loadCustomers()
            try Task.checkCancellation()
            directory = .loaded(users)
        } catch {
            directory = Task.isCancelled ? previous : .failed
        }
    }
}
