import CoveDomain
import SwiftUI

struct HomeView: View {
    let model: SessionViewModel
    @State private var hidden = false

    var body: some View {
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
}
