import Foundation

public struct Customer: Identifiable, Equatable, Sendable {
    public let id: Int
    public let name: String
    public let username: String
    public let email: String

    public init(id: Int, name: String, username: String, email: String) {
        self.id = id
        self.name = name
        self.username = username
        self.email = email
    }
}

public struct Account: Identifiable, Equatable, Sendable {
    public enum Kind: Sendable { case current, savings, creditCard }

    public let id: String
    public let kind: Kind
    public let suffix: String
    public let balance: Decimal

    public init(id: String, kind: Kind, suffix: String, balance: Decimal) {
        self.id = id
        self.kind = kind
        self.suffix = suffix
        self.balance = balance
    }
}

public struct AccountSummary: Equatable, Sendable {
    public let accounts: [Account]

    public var depositBalance: Decimal {
        accounts.reduce(Decimal.zero) { total, account in
            switch account.kind {
            case .current, .savings: total + account.balance
            case .creditCard: total
            }
        }
    }
}

public protocol AccountRepository: Sendable {
    func accounts() -> [Account]
}

public struct GetAccountSummary {
    private let repository: any AccountRepository

    public init(repository: any AccountRepository) {
        self.repository = repository
    }

    public func callAsFunction() -> AccountSummary {
        AccountSummary(accounts: repository.accounts())
    }
}
