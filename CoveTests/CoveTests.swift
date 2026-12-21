import XCTest
@testable import Cove

private actor StubService: CustomerService {
    private(set) var calls = 0
    private let responses: [[Customer]?]

    init(_ responses: [[Customer]?]) { self.responses = responses }

    func fetch() async throws -> [Customer] {
        defer { calls += 1 }
        guard responses.indices.contains(calls), let users = responses[calls] else {
            throw URLError(.notConnectedToInternet)
        }
        return users
    }
}

final class CoveTests: XCTestCase {
    private let first = Customer(id: 1, name: "Ali", username: "Ali", email: "a@example.org")
    private let last = Customer(id: 10, name: "Jo", username: "Jo.X", email: "j@example.org")

    func testSterlingBalances() {
        XCTAssertEqual(Account.samples.map(\.amount), ["£5,250.00", "£12,750.00", "£1,200.00"])
        XCTAssertEqual(Account.deposits.reduce(0) { $0 + $1.balance }, 18000)
    }

    @MainActor func testOriginalLoginWorksBeforeRequestCompletes() async {
        let model = CustomerModel(service: StubService([[last, first]]))
        XCTAssertNil(model.login(username: "testuser", password: "Password123"))
        XCTAssertEqual(model.customerID, 1)
        await model.load()
        XCTAssertEqual(model.profile, .loaded(first))
    }

    @MainActor func testInvalidLoginNeverOpensSession() async {
        let model = CustomerModel(service: StubService([[first]]))
        XCTAssertEqual(model.login(username: " ", password: "x"), .missingUsername)
        XCTAssertEqual(model.login(username: "Ali", password: ""), .missingPassword)
        XCTAssertEqual(model.login(username: "testuser", password: "wrong"), .invalidCredentials)
        XCTAssertEqual(model.login(username: "Ali", password: "Password123"), .loading)
        await model.load()
        XCTAssertEqual(model.login(username: "2", password: "Password123"), .invalidCredentials)
        XCTAssertNil(model.customerID)
    }

    @MainActor func testAPINamesIDsAndLogout() async {
        let model = CustomerModel(service: StubService([[last, first]]))
        await model.load()
        for user in [last, first] {
            for input in [String(user.id), "  " + user.username.uppercased()] {
                XCTAssertNil(model.login(username: input, password: "Password123"))
                XCTAssertEqual(model.profile, .loaded(user))
                model.logout()
                XCTAssertEqual(model.profile, .idle)
                XCTAssertNil(model.customerID)
            }
        }
    }

    @MainActor func testReuseAndExplicitRefresh() async {
        let service = StubService([[first, last], [last, first]])
        let model = CustomerModel(service: service)
        await model.load()
        XCTAssertNil(model.login(username: "10", password: "Password123"))
        await model.load()
        let cachedCount = await service.calls
        XCTAssertEqual(cachedCount, 1)
        await model.load(refresh: true)
        let refreshedCount = await service.calls
        XCTAssertEqual(refreshedCount, 2)
        XCTAssertEqual(model.profile, .loaded(last))
    }

    @MainActor func testOfflineLoginAndRetry() async {
        let model = CustomerModel(service: StubService([nil, [first]]))
        await model.load()
        XCTAssertEqual(model.login(username: "Ali", password: "Password123"), .unavailable)
        XCTAssertNil(model.login(username: "testuser", password: "Password123"))
        XCTAssertEqual(model.profile, .failed)
        await model.load(refresh: true)
        XCTAssertEqual(model.profile, .loaded(first))
    }

    @MainActor func testMissingCustomerNeverFallsBackToAnotherUser() async {
        let model = CustomerModel(service: StubService([[last], [first], []]))
        await model.load()
        XCTAssertNil(model.login(username: "10", password: "Password123"))
        await model.load(refresh: true)
        XCTAssertEqual(model.profile, .failed)
        await model.load(refresh: true)
        XCTAssertEqual(model.directory, .failed)
    }

    func testAPIResponse() throws {
        let data = Data("""
        [{"id":10,"name":"Jo","username":"Jo.X","email":"j@example.org","phone":"123"},
         {"id":1,"name":"Ali","username":"Ali","email":"a@example.org"}]
        """.utf8)
        XCTAssertEqual(try UsersAPI.decode(data, status: 200), [first, last])
        XCTAssertThrowsError(try UsersAPI.decode(data, status: 503))
        XCTAssertThrowsError(try UsersAPI.decode(Data("{}".utf8), status: 200))
    }
}
