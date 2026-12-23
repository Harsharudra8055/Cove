# Cove verification checklist

This AI-assisted implementation follows the revised brief and uses Clean Architecture with MVVM.

## Core flows

| Requirement | Implementation | How to verify |
|---|---|---|
| Launch | Launch.storyboard displays Cove. The app does no timed splash work. | Cold-launch the app. Login can appear before the directory finishes loading. |
| Login | LoginView has a username or ID field, SecureField, validation and a demo chooser. | Submit blank fields, try a wrong password, then use testuser / Password123. LoginFlow checks the blank-username error and successful login. |
| REST data | UsersAPI requests GET /users from JSONPlaceholder, validates HTTP status and decodes the public directory. | Choose a profile or enter an ID from the table below. Check the name, username and email on Home and Profile. |
| Loading and recovery | Login and customer panels distinguish loading, success and failure. Refresh resolves the same ID. | Disable the network before launch. Sign in as testuser. Account rows remain available. Reconnect and tap Retry. CoveTests covers failure, retry, empty responses and a missing ID. |
| Account summary | Local sample balances use Decimal and UK currency formatting. Only the last four digits are stored. | Check Current `****` 1234 at £5,250.00, Savings `****` 5678 at £12,750.00 and Credit Card `****` 9012 at £1,200.00. The combined balance excludes credit. |
| Tabs | Authentication gates the TabView. Home and Profile read the same observed model. | LoginFlow checks no tabs before login, switches tabs, verifies selection and checks the profile. Payments and Cards are intentionally placeholders. |
| Request reuse | Changing tabs does not reload the directory. | The reuse test verifies one request across repeated loads and a second request after explicit refresh. |

## Bonus features

- Log out in Profile to discard the selected ID and return to Login. A fresh launch always starts signed out.
- Pull down on Home to refresh. Use Retry after a failed request.
- Open an account to see its masked number, currency and balance. Toggle the eye on either screen. Hidden values use a privacy-safe accessibility label.
- The interface follows system appearance, uses Dynamic Type, and adjusts account rows for larger fonts. VoiceOver labels identify privacy controls and read the final four digits separately. A full manual VoiceOver audit remains outstanding.

## Technical checks

| Check | Verification |
|---|---|
| Swift and SwiftUI | The app target contains the composition root, presentation layer, assets and system launch storyboard. |
| Clean Architecture | CoveDomain has no package dependencies. CoveData depends on CoveDomain. The app composes both. The dependency graph is in [Package.swift](CoveCore/Package.swift). |
| MVVM | SessionViewModel owns observable state on the main actor. HomeView, LoginView, ProfileView and BankingTabs render it. |
| Dependency injection | The composition root injects repositories and use cases. UsersAPI accepts an async transport so tests can inspect requests without a network. |
| App tests | Run Command-U on the Cove scheme for 11 XCTest unit tests and two XCUITests. The latter cover the user menu, typed credentials, failed request, retry, privacy, details, tab selection and logout. |
| Package tests | Run `swift test --package-path CoveCore` for four Swift Testing checks covering GET /users, HTTP failure, malformed data and an empty directory. |
| Build and sharing | [README](README.md) contains build steps, framework choices and limitations. Share the complete clean-architecture branch including the local package. |

## Verification scope

- Simulator target is iPhone 17 running iOS 26.2 with Xcode 27.2. Physical devices and App Store distribution are outside this demo.
- A separate smoke check using the live UsersAPI and SessionViewModel verified all ten returned usernames and their numeric IDs. The checked-in tests use fixtures.
- To check Dynamic Type, set Extra Extra Large in the simulator, then open Home and scroll to Credit Card. Repeat in dark mode. The accessibility labels are implemented, with a manual VoiceOver audit still outstanding.

## Demo directory

The menu follows the live response. At verification these profiles accepted the mock password `Password123`.

| ID | Username | Customer |
|---|---|---|
| 1 | `Bret` | Leanne Graham |
| 2 | `Antonette` | Ervin Howell |
| 3 | `Samantha` | Clementine Bauch |
| 4 | `Karianne` | Patricia Lebsack |
| 5 | `Kamren` | Chelsey Dietrich |
| 6 | `Leopoldo_Corkery` | Mrs. Dennis Schulist |
| 7 | `Elwyn.Skiles` | Kurtis Weissnat |
| 8 | `Maxime_Nienow` | Nicholas Runolfsdottir V |
| 9 | `Delphine` | Glenna Reichert |
| 10 | `Moriah.Stanton` | Clementina DuBuque |
