# Cove

A SwiftUI retail banking demo for iPhone, built with AI assistance. It uses mock sign-in, public customer profiles and local accounts.

## Run

Open **Cove.xcodeproj** in Xcode 27.2, select the **Cove** scheme and an iPhone simulator running iOS 17 or later, then press **⌘R**. Keep the adjacent **CoveCore** folder in place. It is a local Swift package with no third-party dependencies.

Sign in with **testuser** and **Password123**, or tap **Choose demo user** and choose a profile. The login accepts case-insensitive API usernames and numeric IDs. Never enter real credentials. Only the public directory is requested. The app sends no password and saves no session.

Home shows the selected customer and three sample accounts. Tap an account for details or the eye to hide balances. Pull down to refresh. If the directory is unavailable, use testuser to explore the accounts and tap Retry when online. Log out from Profile.

## Clean Architecture with MVVM

| Component | Responsibility and rationale |
|---|---|
| [CoveDomain](CoveCore/Sources/CoveDomain) | Defines entities, repository protocols and the SignIn, LoadCustomers and GetAccountSummary use cases. This module depends only on Foundation, so business rules can run without SwiftUI or HTTP. |
| [CoveData](CoveCore/Sources/CoveData) | Implements the domain protocols. UsersAPI uses URLSession with async/await for GET [/users](https://jsonplaceholder.typicode.com/users). It checks the response and maps JSON into customers. SampleAccounts supplies local GBP balances. |
| [Presentation](Cove/Presentation) | SwiftUI renders SessionViewModel on the main actor. One observable directory per window avoids refetching when TabView switches screens. NavigationStack keeps account details inside Home. |
| [App](Cove/App) | Connects implementations to use cases with initializer injection. The Debug build supports deterministic UI fixtures. The system launch storyboard has no timed delay. |

The current and savings accounts total **£18,000.00**. The credit card balance is displayed separately. Decimal arithmetic avoids binary rounding errors. Only the last four digits of each sample account are stored.

## Verify

- Press **⌘U** on the Cove scheme to run 11 XCTest unit tests and two UI tests. They cover login, failure recovery, logout, account details, privacy, tab selection and request reuse.
- From the repository root, run `swift test --package-path CoveCore` for four offline request and decoding tests. They use an injected transport.
- See the [requirements checklist](CHECKLIST.md) for manual checks.

## Limitations

All profiles share the same sample accounts and password. Payments and Cards are placeholders. The public API can be unavailable. This is a portrait iPhone demo. Physical devices need a signing team and a unique bundle identifier.
