# Cove verification checklist

This AI-assisted implementation follows the revised brief and uses Clean Architecture with MVVM.

## Core flows

| Requirement | Implementation | How to verify |
|---|---|---|
| Launch | Launch.storyboard displays Cove. The app does no timed splash work. | Cold-launch the app. Login can appear before the directory finishes loading. |
| Login | LoginView has a username or ID field, SecureField, validation and a demo chooser. | Submit blank fields, try a wrong password, then use testuser / Password123. LoginFlow checks the blank-username error and successful login. |
| REST data | UsersAPI requests GET /users from JSONPlaceholder, validates HTTP status and decodes the public directory. | Sign in with a username or ID from the README. Check the name, username and email on Home and Profile. |
| Loading and recovery | Login and customer panels distinguish loading, success and failure. Refresh resolves the same ID. | Disable the network before launch. Sign in as testuser. Account rows remain available. Reconnect and tap Retry. CoveTests covers failure, retry, empty responses and a missing ID. |
| Account summary | Local sample balances use Decimal and UK currency formatting. Only the last four digits are stored. | Check Current •••• 1234 at £5,250.00, Savings •••• 5678 at £12,750.00 and Credit Card •••• 9012 at £1,200.00. The combined balance excludes credit. |
| Tabs | Authentication gates the TabView. Home and Profile read the same observed model. | LoginFlow checks no tabs before login, switches tabs, verifies selection and checks the profile. Payments and Cards are intentionally placeholders. |
| Request reuse | Changing tabs does not reload the directory. | The reuse test verifies one request across repeated loads and a second request after explicit refresh. |

## Bonus features

- Log out in Profile to discard the selected ID and return to Login. A fresh launch always starts signed out.
- Pull down on Home to refresh. Use Retry after a failed request.
- Open an account to see its masked number, currency and balance. Toggle the eye on either screen. Hidden values use a privacy-safe accessibility label.
- The interface follows system appearance, uses Dynamic Type, and adjusts account rows for larger fonts. VoiceOver labels identify privacy controls and read the final four digits separately. A full manual VoiceOver audit remains outstanding.

## Technical checks

Open Cove.xcodeproj, select the Cove scheme and an iPhone simulator, then press Command-U. The suite includes twelve XCTest unit tests and one XCUITest. The UI test uses a Debug-only directory fixture. Normal launches use the public endpoint.

The domain owns the business rules and repository protocols. Test the boundary from the project root with `swiftc -swift-version 6 -typecheck Cove/Domain/*.swift`. DomainTests verifies injected balances, username matching, directory order and duplicate rejection. CoveTests covers session state, recovery, API response handling and GBP formatting. See the README for the dependency flow.

## Verification environment

- iPhone 17 simulator, iOS 26.2, Xcode 27.2. The UI flow was exercised in light mode at the standard text size and dark mode at Extra Extra Large. Scroll Home to reach the final account when using larger text.
- Separate live smoke check with the app’s UsersAPI and SessionViewModel verified all ten returned usernames and their numeric IDs. The checked-in test suite works offline.
- Release build verified for the simulator. Physical-device signing and App Store distribution are outside the demo.
