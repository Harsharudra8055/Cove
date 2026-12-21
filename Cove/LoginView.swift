import SwiftUI

struct LoginView: View {
    let model: CustomerModel
    @State private var username = ""
    @State private var password = ""
    @State private var error: LoginError?
    @FocusState private var focus: Field?
    private enum Field { case username, password }

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                Wordmark().font(.largeTitle).foregroundStyle(.white)
                    .padding(.vertical, 36)
                VStack(alignment: .leading, spacing: 20) {
                    Text("Welcome back").font(.title.bold())
                    field("Username or ID", symbol: "person", active: focus == .username) {
                        TextField("Enter username or ID", text: $username)
                            .focused($focus, equals: .username)
                            .submitLabel(.next)
                            .onSubmit { focus = .password }
                    }
                    field("Password", symbol: "lock", active: focus == .password) {
                        SecureField("Enter password", text: $password)
                            .focused($focus, equals: .password)
                            .submitLabel(.go)
                            .onSubmit(login)
                    }
                    if let error {
                        Text(error.localizedDescription).foregroundStyle(.red).font(.callout)
                    }
                    Button(action: login) {
                        Label("Log in", systemImage: "arrow.right")
                            .font(.headline).frame(maxWidth: .infinity, minHeight: 52)
                            .background(Color.lagoon, in: RoundedRectangle(cornerRadius: 16))
                            .foregroundStyle(.white)
                    }
                    Divider()
                    switch model.directory {
                    case .idle, .loading:
                        ProgressView("Loading demo users…").frame(maxWidth: .infinity)
                    case .failed:
                        Text("Can’t load demo users. Retry or use testuser to explore offline.")
                            .font(.callout)
                        Button("Retry") { Task { await model.load(refresh: true) } }
                            .buttonStyle(.bordered)
                    case .loaded(let users):
                        Menu {
                            ForEach(users) { user in
                                Button("\(user.id) · \(user.username)") {
                                    username = user.username
                                    password = CustomerModel.demoPassword
                                    focus = nil
                                    error = nil
                                }
                            }
                        } label: {
                            Label("Choose demo user", systemImage: "person.2")
                                .font(.headline)
                                .frame(maxWidth: .infinity, minHeight: 48)
                                .background(Color.mint.opacity(0.13), in: RoundedRectangle(cornerRadius: 14))
                        }
                    }
                }
                .padding(24).panel()
                VStack(spacing: 6) {
                    Text("Demo login · testuser").font(.subheadline.bold())
                    Text(CustomerModel.demoPassword).font(.callout.monospaced())
                }
                .foregroundStyle(.secondary).multilineTextAlignment(.center)
            }
            .padding(.horizontal, 20).padding(.bottom, 32)
        }
        .scrollDismissesKeyboard(.interactively)
        .background {
            GeometryReader { proxy in
                Tide().frame(height: max(290, proxy.size.height * 0.39))
            }.ignoresSafeArea()
        }
        .background(Color(.systemGroupedBackground))
        .onChange(of: model.directory) { error = nil }
        .onChange(of: username) { error = nil }
        .onChange(of: password) { error = nil }
    }

    private func field(_ title: String, symbol: String, active: Bool,
                       @ViewBuilder input: () -> some View) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title).font(.subheadline.weight(.semibold))
            HStack(spacing: 12) {
                Image(systemName: symbol).foregroundStyle(.secondary).accessibilityHidden(true)
                input().accessibilityLabel(title).textInputAutocapitalization(.never)
                    .autocorrectionDisabled().frame(minHeight: 52)
            }
            .padding(.horizontal, 14)
            .background(Color(.tertiarySystemFill), in: RoundedRectangle(cornerRadius: 14))
            .overlay(RoundedRectangle(cornerRadius: 14).stroke(active ? Color.accentColor : .clear))
        }
    }

    private func login() {
        focus = nil
        error = model.login(username: username, password: password)
        if error == nil { password = "" }
    }
}
