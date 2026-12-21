import SwiftUI

private let ocean = Color(red: 0.03, green: 0.18, blue: 0.22)

@main
struct CoveApp: App {
    var body: some Scene {
        WindowGroup { SessionView() }
    }
}

private struct SessionView: View {
    @State private var signedIn = false

    var body: some View {
        if signedIn {
            BankingTabs { signedIn = false }
        } else {
            LoginView { signedIn = true }
        }
    }
}

private struct LoginView: View {
    let onLogin: () -> Void
    @State private var username = ""
    @State private var password = ""
    @State private var error: LoginError?

    var body: some View {
        ZStack {
            ocean.ignoresSafeArea()
            ScrollView {
                VStack(spacing: 24) {
                    Label("Cove", systemImage: "water.waves")
                        .font(.largeTitle.bold()).foregroundStyle(.white)
                        .padding(.vertical, 40)
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Welcome back").font(.title.bold())
                        Text("Username").font(.headline)
                        TextField("Enter username", text: $username)
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled()
                            .accessibilityLabel("Username")
                        Text("Password").font(.headline)
                        SecureField("Enter password", text: $password)
                            .accessibilityLabel("Password")
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled()
                            .submitLabel(.go)
                            .onSubmit(login)
                        if let error {
                            Text(error.localizedDescription).foregroundStyle(.red)
                        }
                        Button(action: login) {
                            Text("Log in").font(.headline).frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.borderedProminent).controlSize(.large)
                        .tint(.init(red: 0, green: 0.41, blue: 0.37))
                    }
                    .textFieldStyle(.roundedBorder)
                    .padding(24)
                    .background(Color(.systemBackground), in: RoundedRectangle(cornerRadius: 26))
                    Button("Fill demo credentials") {
                        username = DemoLogin.username
                        password = DemoLogin.password
                        error = nil
                    }
                    .buttonStyle(.bordered)
                    .tint(.white)
                    Text("Demo login only\n\(DemoLogin.username)  /  \(DemoLogin.password)")
                        .font(.callout.monospacedDigit()).multilineTextAlignment(.center)
                        .foregroundStyle(.white)
                }
                .padding(20)
            }
            .scrollDismissesKeyboard(.interactively)
        }
    }

    private func login() {
        if let failure = LoginError.validate(username: username, password: password) {
            error = failure
            return
        }
        password = ""
        onLogin()
    }
}

private struct BankingTabs: View {
    let logout: () -> Void
    @State private var model = CustomerModel(service: UsersAPI())

    var body: some View {
        TabView {
            NavigationStack {
                List {
                    CustomerPanel(model: model)
                    Section("Accounts · Available balance") {
                        ForEach(Account.samples) { account in
                            NavigationLink {
                                List {
                                    LabeledContent("Number", value: "**** " + account.suffix)
                                    LabeledContent("Available balance", value: account.amount)
                                }
                                .navigationTitle(account.type)
                            } label: {
                                AccountRow(account: account)
                            }
                        }
                    }
                }
                .navigationTitle("Cove")
                .refreshable { await model.load(refresh: true) }
            }
            .tabItem { Label("Home", systemImage: "house.fill") }

            ContentUnavailableView("Payments", systemImage: "arrow.left.arrow.right",
                                   description: Text("Transfers are unavailable in this demo."))
                .tabItem { Label("Payments", systemImage: "arrow.left.arrow.right") }
            ContentUnavailableView("Cards", systemImage: "creditcard",
                                   description: Text("Card controls are unavailable in this demo."))
                .tabItem { Label("Cards", systemImage: "creditcard.fill") }

            NavigationStack {
                List {
                    CustomerPanel(model: model, profile: true)
                    Button("Log out", role: .destructive, action: logout)
                }
                .navigationTitle("Profile")
            }
            .tabItem { Label("Profile", systemImage: "person.fill") }
        }
        .tint(.teal)
        .task { await model.load() }
    }
}

private struct CustomerPanel: View {
    let model: CustomerModel
    var profile = false

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            switch model.state {
            case .idle, .loading:
                ProgressView("Loading customer…").tint(.white)
            case .loaded(let customer):
                Text(profile ? "Customer" : "Welcome back").foregroundStyle(.mint)
                Text(customer.name).font(.title2.bold())
                Text("@" + customer.username)
                Text(customer.email)
            case .failed:
                Text("Couldn’t load your details. Check your connection and try again.")
                Button("Retry") { Task { await model.load(refresh: true) } }
                    .buttonStyle(.bordered).tint(.white)
            }
        }
        .padding(.vertical, 12)
        .foregroundStyle(.white)
        .listRowBackground(ocean)
    }
}

private struct AccountRow: View {
    let account: Account

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: account.symbol)
                .frame(width: 38, height: 38)
                .background(.teal.opacity(0.13), in: Circle())
                .accessibilityHidden(true)
            ViewThatFits(in: .horizontal) {
                HStack {
                    identity.fixedSize(horizontal: true, vertical: false)
                    Spacer()
                    Text(account.amount).bold().fixedSize()
                }
                VStack(alignment: .leading) {
                    identity
                    Text(account.amount).bold()
                }
            }
        }
        .padding(.vertical, 10)
        .accessibilityElement(children: .combine)
    }

    private var identity: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(account.type).font(.headline)
            Text("**** " + account.suffix).foregroundStyle(.secondary)
                .accessibilityLabel("Ending in " + account.suffix.map(String.init).joined(separator: " "))
        }
    }
}
