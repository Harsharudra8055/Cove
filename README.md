# Cove

AI-generated learning reference. The supplied assessment prohibits AI assistance during the assessment.

## Run

Open Cove.xcodeproj in Xcode 27.2, select the Cove scheme and an iPhone simulator running iOS 17 or later, then press Command-R. Tap **Fill demo credentials**, then **Log in**, or enter **testuser** and **Password123**. Never enter real credentials. Press Command-U for five offline unit tests and one UI test covering login, tab switching and logout.

## Design

- The system launch storyboard displays the wordmark until SwiftUI is ready. Login validation is a pure function. Login fields stay local to the view and the session lasts until logout or process termination.
- SwiftUI owns navigation through TabView and NavigationStack. A single main-actor observable view model drives Home and Profile. Its lifetime follows the signed-in tab container. Loading once here avoids a request on every tab switch.
- CustomerService separates the model from transport. UsersAPI uses URLSession and async/await to GET https://jsonplaceholder.typicode.com/users, checks the HTTP status and selects the first decoded customer. An actor fake supplies deterministic results and counts calls in tests. No third-party dependencies are needed.
- Local accounts use Decimal and Indian rupee formatting (INR, en_IN). Only the final four digits are stored. Tap a row for details, pull down on Home to refresh or use Retry after failure. Log out from Profile.

## Limits

Portrait iPhone demo. Credentials are public constants. The public profile is unrelated to the login. There is no real authentication, persistent session, transaction processing or offline customer cache. Payments and Cards are placeholders. A failed refresh replaces the customer panel with an error while sample accounts remain visible.
