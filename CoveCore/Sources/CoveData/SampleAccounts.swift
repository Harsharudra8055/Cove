import CoveDomain

public struct SampleAccounts: AccountRepository {
    public init() {}

    public func accounts() -> [Account] {
        [
            Account(id: "current", kind: .current, suffix: "1234", balance: 5250),
            Account(id: "savings", kind: .savings, suffix: "5678", balance: 12750),
            Account(id: "card", kind: .creditCard, suffix: "9012", balance: 1200)
        ]
    }
}
