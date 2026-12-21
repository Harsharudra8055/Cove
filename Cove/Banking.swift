import Foundation

struct Account: Identifiable {
    let type: String
    let suffix: String
    let balance: Decimal
    let symbol: String
    var id: String { suffix }
    var amount: String { Self.sterling(balance) }

    static func sterling(_ value: Decimal) -> String {
        value.formatted(.currency(code: "GBP").locale(Locale(identifier: "en_GB")))
    }

    static let deposits = [
        Account(type: "Current Account", suffix: "1234", balance: 5250, symbol: "banknote"),
        Account(type: "Savings Account", suffix: "5678", balance: 12750, symbol: "leaf")
    ]
    static let samples = deposits + [
        Account(type: "Credit Card", suffix: "9012", balance: 1200, symbol: "creditcard")
    ]
}

struct Customer: Identifiable, Decodable, Equatable, Sendable {
    let id: Int
    let name: String
    let username: String
    let email: String
}
