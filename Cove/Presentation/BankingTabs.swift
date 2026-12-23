import SwiftUI

struct BankingTabs: View {
    let model: SessionViewModel

    var body: some View {
        TabView {
            HomeView(model: model)
                .tabItem { Label("Home", systemImage: "house.fill") }
            placeholder("Payments", symbol: "arrow.left.arrow.right",
                        message: "Transfers are unavailable in this demo.")
            placeholder("Cards", symbol: "creditcard.fill",
                        message: "Card controls are unavailable in this demo.")
            ProfileView(model: model)
                .tabItem { Label("Profile", systemImage: "person.fill") }
        }
    }

    private func placeholder(_ title: String, symbol: String, message: String) -> some View {
        ScrollView {
            VStack(spacing: 16) {
                Image(systemName: symbol).font(.largeTitle).foregroundStyle(.tint)
                    .frame(width: 88, height: 88).background(.mint.opacity(0.14), in: Circle())
                    .accessibilityHidden(true)
                Text(title).font(.title.bold()).accessibilityAddTraits(.isHeader)
                Text(message).foregroundStyle(.secondary).multilineTextAlignment(.center)
            }
            .padding(28).frame(maxWidth: .infinity)
            .containerRelativeFrame(.vertical) { size, _ in size * 0.9 }
        }
        .background(Color.page)
        .tabItem { Label(title, systemImage: symbol) }
    }
}
