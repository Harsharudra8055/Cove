import CoveDomain
import XCTest
@testable import Cove

private struct Customers: CustomerRepository {
    let users: [Customer]
    func fetch() async throws -> [Customer] { users }
}

private struct Accounts: AccountRepository {
    func accounts() -> [Account] {
        [
            Account(id: "a", kind: .creditCard, suffix: "2000", balance: 1000),
            Account(id: "b", kind: .savings, suffix: "2000", balance: 350),
            Account(id: "c", kind: .current, suffix: "9876", balance: -50)
        ]
    }
}

@MainActor
final class DomainTests: XCTestCase {
    func testSummaryExcludesCreditAndPreservesMatchingSuffixes() {
        let summary = GetAccountSummary(repository: Accounts())()
        XCTAssertEqual(summary.depositBalance, 300)
        XCTAssertEqual(Set(summary.accounts.map(\.id)).count, 3)
    }

    func testDirectorySortsUnorderedResponses() async throws {
        let a = Customer(id: 3, name: "A", username: "a", email: "a@example.org")
        let b = Customer(id: 1, name: "B", username: "b", email: "b@example.org")
        let users = try await LoadCustomers(repository: Customers(users: [a, b]))()
        XCTAssertEqual(users, [b, a])
    }

    func testDuplicateIDsAreRejected() async throws {
        let user = Customer(id: 2, name: "A", username: "a", email: "a@example.org")
        do {
            _ = try await LoadCustomers(repository: Customers(users: [user, user]))()
            XCTFail("The directory must have unique customer IDs.")
        } catch LoadCustomers.Failure.duplicateID {
            // Expected rejection before any session can select an ambiguous identity.
        }
    }

    func testSignInDependsOnlyOnSuppliedDirectoryAndPassword() throws {
        let customer = Customer(id: 47, name: "A", username: "alex", email: "a@example.org")
        let signIn = SignIn(demoPassword: "mock")
        let id = try signIn(username: " Alex ", password: "mock", directory: .ready([customer]))
        XCTAssertEqual(id, 47)
        XCTAssertThrowsError(try signIn(username: "alex", password: "wrong", directory: .ready([customer])))
    }
}
