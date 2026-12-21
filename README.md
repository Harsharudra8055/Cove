# Cove

Cove is a SwiftUI retail banking demo for iPhone.

AI-generated learning reference. The supplied assessment prohibits AI assistance during the assessment.

## Run

Open Cove.xcodeproj in Xcode 27.2, select the Cove scheme and an iPhone simulator running iOS 17 or later, then press Command-R. Tap **Choose demo user**, select a profile, then **Log in**, or enter **testuser** and **Password123**. Never enter real credentials. Press Command-U for eight offline unit tests and one UI test covering login, balance privacy, account details, tab switching and logout.

## Demo users

Enter a username (case insensitive) or numeric ID with the shared mock password `Password123`. The original `testuser` alias opens ID 1. The chooser fills both fields. The session stores only the selected ID in memory. The menu follows the live response and the table below shows the ten profiles at verification time. No credentials are sent to the API.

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

## How it works

- The launch storyboard shows the Cove wordmark until SwiftUI is ready. Login appears immediately and starts loading the public directory. No launch timer or external dependency is required.
- SwiftUI views handle presentation, focus and navigation. An observable, main-actor CustomerModel owns loading, validation and the selected customer ID. One instance per window serves Login, Home and Profile. Logging out discards the selection, tab state and navigation history.
- UsersAPI implements CustomerService using URLSession and async/await. It sends a public GET to [JSONPlaceholder /users](https://jsonplaceholder.typicode.com/users) and decodes id, username, name and email. The model reuses the in-memory directory across tabs. Refresh fetches a new list and resolves the same ID. A missing profile never falls back to someone else.
- If loading fails, retry or use testuser to see sample accounts offline. Home supports pull-to-refresh. Use the eye button to hide amounts, tap an account for details and use Profile to log out.
- Accounts use local Decimal values formatted as GBP. Current (£5,250.00) and savings (£12,750.00) total £18,000.00. The £1,200.00 credit card balance is separate. Only the last four digits of each number are stored.

## Tests and limitations

XCTest uses an injected fake for model tests. The UI test launches the Debug app with `-fixtureUsers` for deterministic login, profile, navigation, privacy and logout checks. A normal run uses the live API. No third-party packages are required.

JSONPlaceholder supplies public profiles only. All profiles share the same sample accounts and demo password. No passwords or sessions are saved. Payments and Cards are placeholders. The simulator build is for iPhone in portrait orientation. Physical devices require a signing team and an available bundle ID.

See the [verification checklist](CHECKLIST.md) for the requirements, test coverage and manual checks.
