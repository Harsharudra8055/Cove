import XCTest
@testable import Cove

private actor StubService: CustomerService {
    var calls = 0
    let customer = Customer(name: "Sam Lee", username: "sam", email: "sam@example.org")
    let failFirst: Bool

    init(failFirst: Bool = false) { self.failFirst = failFirst }

    func fetch() async throws -> Customer {
        calls += 1
        if failFirst && calls == 1 { throw URLError(.notConnectedToInternet) }
        return customer
    }

}

final class CoveTests: XCTestCase {
    func testIndianRupeeBalances() {
        XCTAssertEqual(Account.samples.map(\.amount), ["₹5,250.00", "₹12,750.00", "₹1,200.00"])
        let large = Account(type: "Savings", suffix: "1000", balance: 1234567, symbol: "leaf")
        XCTAssertEqual(large.amount, "₹12,34,567.00")
    }

    func testDemoLogin() {
        XCTAssertNil(LoginError.validate(username: "testuser", password: "Password123"))
        XCTAssertEqual(LoginError.validate(username: "testuser", password: "wrong"), .invalidCredentials)
    }

    func testMissingFields() {
        XCTAssertEqual(LoginError.validate(username: "  ", password: "x"), .missingUsername)
        XCTAssertEqual(LoginError.validate(username: "testuser", password: ""), .missingPassword)
    }

    @MainActor func testCustomerIsReused() async {
        let service = StubService()
        let model = CustomerModel(service: service)
        await model.load()
        await model.load()
        let calls = await service.calls
        XCTAssertEqual(calls, 1)
        XCTAssertEqual(model.state, .loaded(service.customer))
    }

    @MainActor func testRetryAfterNetworkFailure() async {
        let service = StubService(failFirst: true)
        let model = CustomerModel(service: service)
        await model.load()
        XCTAssertEqual(model.state, .failed)
        await model.load(refresh: true)
        XCTAssertEqual(model.state, .loaded(service.customer))
    }
}
