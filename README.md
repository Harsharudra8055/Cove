# Cove

Cove is a SwiftUI retail banking demo for iPhone.

AI-assisted implementation of the revised Clean Architecture and MVVM brief.

## Run

Open Cove.xcodeproj in Xcode 27.2, select the Cove scheme and an iPhone simulator running iOS 17 or later, then press Command-R. Tap **Choose demo user**, select a profile, then **Log in**, or enter **testuser** and **Password123**. Never enter real credentials. Press Command-U for twelve offline unit tests and one UI test covering login, balance privacy, account details, tab switching and logout.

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

## Clean Architecture with MVVM

One iOS application target keeps the project easy to run. The four source folders separate responsibilities. Domain has no dependency on SwiftUI, URLSession, JSON or the other layers.

| Folder | Responsibility |
|---|---|
| [Domain](Cove/Domain) | Customer and account models, repository protocols and three use cases. SignIn validates mock credentials. LoadCustomers orders profiles and rejects duplicate IDs. GetAccountSummary excludes credit from the deposit total. |
| [Data](Cove/Data) | UsersAPI uses URLSession with async/await for GET [/users](https://jsonplaceholder.typicode.com/users). It checks the HTTP status and maps JSON to domain customers. SampleAccounts supplies the three local GBP accounts. |
| [Presentation](Cove/Presentation) | SwiftUI views render observable SessionViewModel state on the main actor. The view model calls use cases. TabView and NavigationStack share the session and keep navigation local to the signed-in screens. |
| [App](Cove/App) | CoveApp connects repositories to use cases and injects them into the view model. The Debug UI test can substitute a deterministic directory. |

The system launch screen shows the wordmark without a timer. Login loads the directory once. Tab changes reuse it. Pull down on Home to refresh or use Retry after a failure. Refresh looks up the same ID even when the server changes the order. The testuser alias still works offline.

Tap an account to see its masked number and balance. The eye hides amounts across Home and details. The current and savings balances total £18,000.00. The £1,200.00 credit card balance is separate. Log out in Profile to clear the selected ID and reset navigation.

## Tests and limitations

XCTest uses an injected fake for model tests. The UI test launches the Debug app with `-fixtureUsers` for deterministic login, profile, navigation, privacy and logout checks. A normal run uses the live API. No third-party packages are required.

JSONPlaceholder supplies public profiles only. All profiles share the same sample accounts and demo password. No passwords or sessions are saved. Payments and Cards are placeholders. The simulator build is for iPhone in portrait orientation. Physical devices require a signing team and an available bundle ID.

See the [verification checklist](CHECKLIST.md) for the requirements, test coverage and manual checks.
