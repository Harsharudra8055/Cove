import CoveDomain
import SwiftUI

struct Initials: View {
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

struct CustomerPanel: View {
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
