import Foundation

struct Customer: Identifiable, Equatable, Sendable {
    let id: Int
    let name: String
    let username: String
    let email: String
}

struct Account: Identifiable, Equatable, Sendable {
    enum Kind: Sendable { case current, savings, creditCard }

    let id: String
    let kind: Kind
    let suffix: String
    let balance: Decimal
}

struct AccountSummary: Equatable, Sendable {
    let accounts: [Account]

    var depositBalance: Decimal {
        accounts.reduce(Decimal.zero) { total, account in
            switch account.kind {
            case .current, .savings: total + account.balance
            case .creditCard: total
            }
        }
    }
}

protocol AccountRepository: Sendable {
    func accounts() -> [Account]
}

struct GetAccountSummary {
    let repository: any AccountRepository

    func callAsFunction() -> AccountSummary {
        AccountSummary(accounts: repository.accounts())
    }
}
