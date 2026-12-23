import SwiftUI

struct BankingTabs: View {
    let model: SessionViewModel
    @State private var hidden = false

    var body: some View {
        TabView {
            NavigationStack {
                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {
                        HStack {
                            Wordmark().font(.title2).foregroundStyle(.tint)
                            Spacer()
                            if case .loaded(let user) = model.profile {
                                Initials(customer: user)
                            }
                        }
                        CustomerPanel(model: model)
                        BalancePanel(title: "Current & savings", amount: total, hidden: $hidden)
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Your accounts").font(.title3.bold()).accessibilityAddTraits(.isHeader)
                            accounts
                        }
                    }
                    .padding(.horizontal, 20).padding(.vertical, 14)
                }
                .background(Color.page)
                .refreshable { await model.load(refresh: true) }
            }
            .tabItem { Label("Home", systemImage: "house.fill") }

            placeholder("Payments", symbol: "arrow.left.arrow.right",
                        message: "Transfers are unavailable in this demo.")
            placeholder("Cards", symbol: "creditcard.fill",
                        message: "Card controls are unavailable in this demo.")

            NavigationStack {
                ScrollView {
                    VStack(spacing: 24) {
                        CustomerPanel(model: model, profile: true)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(22).panel()
                        Button(role: .destructive, action: model.logout) {
                            Label("Log out", systemImage: "rectangle.portrait.and.arrow.right")
                                .font(.headline).frame(maxWidth: .infinity, minHeight: 54).panel()
                        }
                    }.padding(20)
                }
                .background(Color.page)
                .navigationTitle("Profile")
            }
            .tabItem { Label("Profile", systemImage: "person.fill") }
        }
    }

    private var accounts: some View {
        VStack(spacing: 0) {
            ForEach(model.summary.accounts) { account in
                if account.id != model.summary.accounts.first?.id { Divider().padding(.leading, 54) }
                NavigationLink {
                    AccountDetail(account: account, hidden: $hidden)
                } label: {
                    AccountRow(account: account, hidden: hidden)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 16).panel()
    }

    private var total: String {
        Account.sterling(model.summary.depositBalance)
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

private struct Initials: View {
    let customer: Customer

    var body: some View {
        let words = customer.name.split(separator: " ")
        let letters = [words.first, words.count > 1 ? words.last : nil].compactMap { $0?.first }
        Text(String(letters).uppercased()).font(.subheadline.bold()).foregroundStyle(.tint)
            .minimumScaleFactor(0.6).lineLimit(1)
            .frame(width: 42, height: 42).background(.mint.opacity(0.17), in: Circle())
            .accessibilityHidden(true)
    }
}

private struct CustomerPanel: View {
    let model: SessionViewModel
    var profile = false

    var body: some View {
        switch model.profile {
        case .idle, .loading:
            ProgressView("Loading customer…").frame(maxWidth: .infinity)
        case .loaded(let customer):
            if profile {
                VStack(alignment: .leading, spacing: 18) {
                    HStack(spacing: 14) {
                        Initials(customer: customer)
                        Text(customer.name).font(.title2.bold())
                    }
                    Divider()
                    detail("Username", value: "@" + customer.username)
                    detail("Email", value: customer.email)
                    detail("Customer ID", value: String(customer.id))
                }
            } else {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Welcome back").font(.subheadline).foregroundStyle(.secondary)
                    Text(customer.name).font(.title.bold()).accessibilityAddTraits(.isHeader)
                    ViewThatFits(in: .horizontal) {
                        Text("@" + customer.username + "  ·  " + customer.email).fixedSize()
                        VStack(alignment: .leading) {
                            Text("@" + customer.username)
                            Text(customer.email)
                        }
                    }.font(.subheadline).foregroundStyle(.secondary)
                }
            }
        case .failed:
            VStack(alignment: .leading, spacing: 10) {
                Text("Couldn’t load your details. Check your connection and try again.")
                Button("Retry") { Task { await model.load(refresh: true) } }
                    .buttonStyle(.bordered)
            }
        }
    }

    private func detail(_ label: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(label).font(.subheadline).foregroundStyle(.secondary)
            Text(value).font(.body.weight(.medium)).textSelection(.enabled)
        }
    }
}
