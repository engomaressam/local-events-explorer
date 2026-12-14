# Local Events Explorer

A SwiftUI app for iOS 26 that lists upcoming events in Texas from a hosted JSON feed. It has three tabs:

- **Events:** search by city, in an animated grid of event cards.
- **Map:** every event on a MapKit map, with Standard, Imagery and Hybrid styles and a My Location button.
- **Saved:** events saved with SwiftData, searchable, with swipe to delete. Each opens a detail screen with a ticket price chart (Swift Charts) and AI event tips. The tips come from Apple's on-device Foundation Models, with written tips when the model is not available.

It was built as the final project of IBM's *Creating iOS Apps Using Swift* course on Coursera.

## Structure

| Folder | What is in it |
|---|---|
| `LocalEventsExplorer/App` | The app entry point and the SwiftData model container |
| `LocalEventsExplorer/Models` | `Event` and `EventsResponse` (Codable feed), `SavedEvent` (SwiftData `@Model`), `EventTip` (`@Generable`) |
| `LocalEventsExplorer/Services` | `EventsService`: `URLSession` with async/await, a status check, JSON decoding |
| `LocalEventsExplorer/ViewModels` | `EventsViewModel` (`@Observable`): loading, errors, filtering by city |
| `LocalEventsExplorer/Views` | `EventCard`, the map, the saved list and the detail screen; `ContentView.swift` holds the tabs and the Events grid |
| `LocalEventsExplorer/Resources` | `Localizable.xcstrings`, the String Catalog |
| `LocalEventsExplorerTests` | Swift Testing unit tests: decoding, filtering, the model, the live feed, the error path |
| `LocalEventsExplorerUITests` | One XCUITest that goes through every screen and saves screenshots |

## Building

The project is generated from `project.yml` with [XcodeGen](https://github.com/yonaskolb/XcodeGen) (`xcodegen generate`); the generated `LocalEventsExplorer.xcodeproj` is committed too. You need Xcode 26 and the iOS 26 SDK.

The GitHub Actions workflow runs on a `macos-26` runner. It:

1. builds the app;
2. runs the unit and UI tests on an iPhone 16 simulator;
3. exports the localizations;
4. packs the project into `LocalEventsExplorer.zip` and builds that ZIP again from a clean unzip.

The event feed is the course's hosted `events.json`.

## License

MIT
