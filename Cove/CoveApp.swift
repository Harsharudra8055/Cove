import SwiftUI

@main
struct CoveApp: App {
    var body: some Scene {
        WindowGroup { SessionView() }
    }
}

private struct SessionView: View {
    @Environment(\.colorScheme) private var scheme
    @State private var model = CustomerModel(service: AppServices.customers)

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
