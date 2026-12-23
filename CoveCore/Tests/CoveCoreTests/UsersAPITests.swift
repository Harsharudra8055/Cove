import CoveData
import CoveDomain
import Foundation
import Testing

struct UsersAPITests {
    private func response(for request: URLRequest, status: Int) throws -> HTTPURLResponse {
        let url = try #require(request.url)
        return try #require(HTTPURLResponse(url: url, statusCode: status, httpVersion: nil, headerFields: nil))
    }

    @Test func getUsersMapsOnlyRequiredFields() async throws {
        let api = UsersAPI { request in
            #expect(request.url?.absoluteString == "https://jsonplaceholder.typicode.com/users")
            #expect(request.httpMethod == "GET")
            #expect(request.httpBody == nil)
            #expect(request.value(forHTTPHeaderField: "Authorization") == nil)
            let data = Data("""
            [{"id":10,"name":"Jo","username":"Jo.X","email":"j@example.org","phone":"123"}]
            """.utf8)
            return (data, try response(for: request, status: 200))
        }
        let users = try await api.fetch()
        #expect(users == [Customer(id: 10, name: "Jo", username: "Jo.X", email: "j@example.org")])
    }

    @Test func rejectsHTTPFailureBeforeDecoding() async {
        let api = UsersAPI { request in
            (Data(), try response(for: request, status: 503))
        }
        await #expect(throws: URLError(.badServerResponse)) { try await api.fetch() }
    }

    @Test func rejectsIncompleteCustomer() async {
        let api = UsersAPI { request in
            (Data("[{}]".utf8), try response(for: request, status: 200))
        }
        await #expect(throws: DecodingError.self) { try await api.fetch() }
    }

    @Test func emptyDirectoryCannotCreateASession() async {
        let api = UsersAPI { request in
            (Data("[]".utf8), try response(for: request, status: 200))
        }
        await #expect(throws: LoadCustomers.Failure.emptyDirectory) {
            try await LoadCustomers(repository: api)()
        }
    }
}
