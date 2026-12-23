import CoveDomain
import SwiftUI

struct BalancePanel: View {
    let title: String
    let amount: String
    @Binding var hidden: Bool
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text("Available balance").font(.subheadline.weight(.medium))
                    .foregroundStyle(Color.seafoam)
                Spacer()
                Button { hidden.toggle() } label: {
                    Image(systemName: hidden ? "eye.slash" : "eye")
                        .frame(width: 44, height: 44)
                        .background(.white.opacity(0.12), in: Circle())
                }
                .accessibilityLabel(hidden ? "Show balances" : "Hide balances")
            }
            Text(hidden ? "••••••" : amount)
                .font(.largeTitle.bold()).monospacedDigit()
                .lineLimit(1).minimumScaleFactor(0.5)
                .accessibilityLabel(hidden ? "Balance hidden" : amount)
            Text(title).font(.footnote.weight(.medium)).padding(.top, 8)
        }
        .foregroundStyle(.white)
        .padding(.horizontal, 22).padding(.top, 14).padding(.bottom, 26)
        .background {
            Tide().overlay(Color.ocean.opacity(typeSize >= .xxLarge ? 0.8 : 0))
                .clipShape(RoundedRectangle(cornerRadius: 24))
        }
    }
}

struct AccountRow: View {
    let account: Account
    let hidden: Bool
    @Environment(\.colorScheme) private var scheme
    @Environment(\.dynamicTypeSize) private var typeSize

    private var iconColor: Color {
        switch account.kind {
        case .savings: return scheme == .dark ? .cyan : .indigo
        case .creditCard: return scheme == .dark ? .orange : .brown
        case .current: return scheme == .dark ? .seafoam : .lagoon
        }
    }

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: account.symbol).font(.headline).foregroundStyle(iconColor)
                .frame(width: 44, height: 44)
                .background(iconColor.opacity(0.12), in: RoundedRectangle(cornerRadius: 15))
                .accessibilityHidden(true)
            ViewThatFits(in: .horizontal) {
                if typeSize < .xxLarge {
                    HStack {
                        identity.fixedSize()
                        Spacer(minLength: 4)
                        amount.fixedSize()
                    }
                }
                VStack(alignment: .leading, spacing: 6) {
                    identity
                    amount
                }.frame(maxWidth: .infinity, alignment: .leading)
            }
            Image(systemName: "chevron.right").font(.caption.bold())
                .foregroundStyle(.tertiary).accessibilityHidden(true)
        }
        .padding(.vertical, 16).contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    private var amount: some View {
        Text(hidden ? "••••" : account.amount).font(.callout.bold()).monospacedDigit()
            .accessibilityLabel(hidden ? "Balance hidden" : account.amount)
    }

    private var identity: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(account.type).font(.subheadline.weight(.semibold))
            Text(account.maskedNumber).font(.footnote.monospacedDigit()).foregroundStyle(.secondary)
                .accessibilityLabel("Ending in " + account.suffix.map(String.init).joined(separator: " "))
        }
    }
}

struct AccountDetail: View {
    let account: Account
    @Binding var hidden: Bool

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                BalancePanel(title: account.type, amount: account.amount, hidden: $hidden)
                VStack(spacing: 16) {
                    LabeledContent("Number", value: account.maskedNumber)
                    Divider()
                    LabeledContent("Currency", value: "GBP (£)")
                }.padding(20).panel()
            }.padding(20)
        }
        .background(Color.page)
        .navigationTitle("Account details")
        .navigationBarTitleDisplayMode(.inline)
    }
}

extension Account {
    var maskedNumber: String { "**** " + suffix }

    var type: String {
        switch kind {
        case .current: "Current Account"
        case .savings: "Savings Account"
        case .creditCard: "Credit Card"
        }
    }

    var symbol: String {
        switch kind {
        case .current: "banknote"
        case .savings: "leaf"
        case .creditCard: "creditcard"
        }
    }

    var amount: String { Self.sterling(balance) }

    static func sterling(_ value: Decimal) -> String {
        value.formatted(.currency(code: "GBP").locale(Locale(identifier: "en_GB")))
    }
}
