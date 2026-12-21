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
            VStack(spacing: 18) {
                Wordmark().font(.largeTitle).foregroundStyle(.white)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.leading, 6).padding(.top, 22).padding(.bottom, 48)
                VStack(alignment: .leading, spacing: 20) {
                    Text("Welcome back").font(.title.bold()).accessibilityAddTraits(.isHeader)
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
                        HStack(spacing: 10) {
                            Text("Log in")
                            Image(systemName: "arrow.right").accessibilityHidden(true)
                        }
                            .font(.headline).frame(maxWidth: .infinity, minHeight: 52)
                            .background(Color.lagoon, in: RoundedRectangle(cornerRadius: 16))
                            .foregroundStyle(.white)
                    }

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
                            HStack(spacing: 8) {
                                Text("Choose demo user")
                                Image(systemName: "chevron.down").font(.caption.bold()).accessibilityHidden(true)
                            }
                                .font(.headline)
                                .frame(maxWidth: .infinity, minHeight: 48)
                                .background(Color.mint.opacity(0.12), in: RoundedRectangle(cornerRadius: 16))
                        }
                    }
                }
                .padding(24).panel()
                VStack(spacing: 5) {
                    Text("Demo credentials").font(.footnote.weight(.medium))
                    Text("testuser  /  " + CustomerModel.demoPassword)
                        .font(.subheadline.monospaced()).foregroundStyle(.primary)
                }
                .foregroundStyle(.secondary).multilineTextAlignment(.center)
            }
            .padding(.horizontal, 20).padding(.bottom, 32)
        }
        .scrollDismissesKeyboard(.interactively)
        .background {
            VStack(spacing: 0) {
                Tide().frame(height: 242)
                Spacer(minLength: 0)
            }.ignoresSafeArea()
        }
        .background(Color.page)
        .onChange(of: model.directory) {
            if error == .loading || error == .unavailable { error = nil }
        }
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
            .background(Color.page, in: RoundedRectangle(cornerRadius: 14))
            .overlay(RoundedRectangle(cornerRadius: 14).stroke(active ? Color.lagoon : Color.secondary.opacity(0.2), lineWidth: active ? 2 : 1))
        }
    }

    private func login() {
        focus = nil
        error = model.login(username: username, password: password)
        if error == nil { password = "" }
    }
}
