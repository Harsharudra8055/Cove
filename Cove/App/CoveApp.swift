import CoveData
import CoveDomain
import SwiftUI

@main
struct CoveApp: App {
    var body: some Scene {
        WindowGroup { SessionView() }
    }
}

private struct SessionView: View {
    @Environment(\.colorScheme) private var scheme
    @State private var model = AppServices.makeSession()

    var body: some View {
        Group {
            if let id = model.customerID {
                BankingTabs(model: model)
                    .id(id)
            } else {
                LoginView(model: model)
            }
        }
        .tint(scheme == .dark ? .seafoam : .lagoon)
        .task { await model.load() }
    }
}

@MainActor
private enum AppServices {
    static func makeSession() -> SessionViewModel {
        SessionViewModel(
            signIn: SignIn(demoPassword: "Password123"),
            loadCustomers: LoadCustomers(repository: customers),
            getSummary: GetAccountSummary(repository: SampleAccounts())
        )
    }

    static var customers: any CustomerRepository {
        #if DEBUG
        let arguments = ProcessInfo.processInfo.arguments
        if arguments.contains("-fixtureUsers") {
            return FixtureUsers(failFirst: arguments.contains("-failFirstRequest"))
        }
        #endif
        return UsersAPI()
    }
}

#if DEBUG
private actor FixtureUsers: CustomerRepository {
    private var shouldFail: Bool

    init(failFirst: Bool) { shouldFail = failFirst }

    func fetch() async throws -> [Customer] {
        if shouldFail {
            shouldFail = false
            throw URLError(.notConnectedToInternet)
        }
        return [Customer(id: 1, name: "Alex Lee", username: "Alex", email: "alex@example.org"),
         Customer(id: 10, name: "Sam Jones", username: "Sam.Jones", email: "sam@example.org")]
    }
}
#endif
