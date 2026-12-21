import SwiftUI

struct BankingTabs: View {
    let model: CustomerModel
    @State private var hidden = false

    var body: some View {
        TabView {
            NavigationStack {
                ScrollView {
                    VStack(alignment: .leading, spacing: 22) {
                        HStack {
                            Wordmark().font(.title.bold())
                            Spacer()
                            Button {
                                hidden.toggle()
                            } label: {
                                Image(systemName: hidden ? "eye.slash" : "eye")
                                    .frame(width: 44, height: 44)
                                    .background(.mint.opacity(0.14), in: Circle())
                            }
                            .accessibilityLabel(hidden ? "Show balances" : "Hide balances")
                        }
                        CustomerPanel(model: model)
                        BalancePanel(title: "Current & savings", amount: total, hidden: hidden)
                        Text("Your accounts").font(.title3.bold())
                        VStack(spacing: 0) {
                            ForEach(Account.samples) { account in
                                if account.id != Account.samples.first?.id { Divider() }
                                NavigationLink {
                                    AccountDetail(account: account, hidden: hidden)
                                } label: {
                                    AccountRow(account: account, hidden: hidden)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(.horizontal, 16).panel().padding(.top, -10)
                    }
                    .padding(20)
                }
                .background(Color(.systemGroupedBackground))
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
                .background(Color(.systemGroupedBackground))
                .navigationTitle("Profile")
            }
            .tabItem { Label("Profile", systemImage: "person.fill") }
        }
    }

    private var total: String {
        Account.sterling(Account.deposits.reduce(0) { $0 + $1.balance })
    }

    private func placeholder(_ title: String, symbol: String, message: String) -> some View {
        VStack(spacing: 14) {
            Image(systemName: symbol).font(.largeTitle).foregroundStyle(.tint)
                .frame(width: 88, height: 88).background(.mint.opacity(0.14), in: Circle())
            Text(title).font(.title.bold())
            Text(message).foregroundStyle(.secondary).multilineTextAlignment(.center)
        }
        .padding(24).frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(.systemGroupedBackground))
        .tabItem { Label(title, systemImage: symbol) }
    }
}

private struct CustomerPanel: View {
    let model: CustomerModel
    var profile = false

    var body: some View {
        switch model.profile {
        case .idle, .loading:
            ProgressView("Loading customer…").frame(maxWidth: .infinity)
        case .loaded(let customer):
            VStack(alignment: .leading, spacing: 6) {
                Text(profile ? "Account holder" : "Welcome back").foregroundStyle(.secondary)
                Text(customer.name).font(.title2.bold())
                if profile { Text("Customer ID · \(customer.id)").font(.subheadline) }
                ViewThatFits(in: .horizontal) {
                    HStack {
                        Text("@" + customer.username)
                        Text("·")
                        Text(customer.email)
                    }.fixedSize()
                    VStack(alignment: .leading) {
                        Text("@" + customer.username)
                        Text(customer.email)
                    }
                }.font(.subheadline).foregroundStyle(.secondary)
            }
        case .failed:
            VStack(alignment: .leading, spacing: 10) {
                Text("Couldn’t load your details. Check your connection and try again.")
                Button("Retry") { Task { await model.load(refresh: true) } }
                    .buttonStyle(.bordered)
            }
        }
    }
}

private struct BalancePanel: View {
    let title: String
    let amount: String
    let hidden: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title).font(.subheadline.weight(.medium)).foregroundStyle(Color.seafoam)
            Text(hidden ? "••••••" : amount).font(.largeTitle.bold()).monospacedDigit()
                .accessibilityLabel(hidden ? "Balance hidden" : amount)
            Text("Available balance").font(.footnote)
        }
        .foregroundStyle(.white)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(24)
        .background { Tide().clipShape(RoundedRectangle(cornerRadius: 24)) }
    }
}

private struct AccountRow: View {
    let account: Account
    let hidden: Bool

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: account.symbol).font(.headline).foregroundStyle(.tint)
                .frame(width: 40, height: 40).background(.mint.opacity(0.14), in: Circle())
            ViewThatFits(in: .horizontal) {
                HStack {
                    identity.fixedSize()
                    Spacer()
                    amount.fixedSize()
                }
                VStack(alignment: .leading, spacing: 6) {
                    identity
                    amount
                }
            }
            Spacer(minLength: 0)
            Image(systemName: "chevron.right").font(.caption.bold()).foregroundStyle(.tertiary)
        }
        .padding(.vertical, 17).contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    private var amount: some View {
        Text(hidden ? "••••" : account.amount).font(.subheadline.bold()).monospacedDigit()
            .accessibilityLabel(hidden ? "Balance hidden" : account.amount)
    }

    private var identity: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(account.type).font(.subheadline.weight(.semibold))
            Text("•••• " + account.suffix).font(.footnote).foregroundStyle(.secondary)
                .accessibilityLabel("Ending in " + account.suffix.map(String.init).joined(separator: " "))
        }
    }
}

private struct AccountDetail: View {
    let account: Account
    let hidden: Bool

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                BalancePanel(title: account.type, amount: account.amount, hidden: hidden)
                VStack(spacing: 16) {
                    LabeledContent("Number", value: "•••• " + account.suffix)
                    Divider()
                    LabeledContent("Currency", value: "GBP (£)")
                }.padding(20).panel()
            }.padding(20)
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle("Account details")
        .navigationBarTitleDisplayMode(.inline)
    }
}
