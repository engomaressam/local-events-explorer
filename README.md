# Local Events Explorer

[![iOS build and tests](https://github.com/engomaressam/local-events-explorer/actions/workflows/ios.yml/badge.svg)](https://github.com/engomaressam/local-events-explorer/actions/workflows/ios.yml)

A SwiftUI app for iOS 26 that lists upcoming events in Texas from a hosted JSON feed, shows them on a map, and keeps the ones you save on the device. It uses MVVM with an `@Observable` view model, `URLSession` with async/await, MapKit, SwiftData, Swift Charts and Apple's on-device Foundation Models.

## Features

- **Events:** search by city, an animated grid of event cards, and a Sort and Filter menu (soonest first or lowest price first, and one category at a time: Concert, Festival, Sports, Theater, Comedy).
- **Map:** every event on a MapKit map, with Standard, Imagery and Hybrid styles and a My Location button.
- **Saved:** events saved with SwiftData, searchable, with swipe to delete. They are still there after a restart.
- **Detail screen:** the venue on a map, a ticket price chart you can scrub (Swift Charts), AI event tips, and a Share button.
- **AI tips:** what to wear, what to bring and when to arrive, generated on the device by Foundation Models (`@Generable`). Where Apple Intelligence is not available, as on the Simulator, the app shows written tips instead and says so.
- **Localization:** every string is in a String Catalog (`Localizable.xcstrings`).

## Screenshots

iPhone 16 simulator, iOS 26.5. The UI test took these on the CI runner.

| Events | Search: Dallas | Map | Map, Hybrid |
|---|---|---|---|
| ![All events, soonest first](docs/screenshots/events.png) | ![Events in Dallas](docs/screenshots/events-dallas.png) | ![Events on the map](docs/screenshots/map.png) | ![Hybrid map style](docs/screenshots/map-hybrid.png) |

| Saved | Detail | Price chart | AI tips |
|---|---|---|---|
| ![Saved events](docs/screenshots/saved.png) | ![Event detail](docs/screenshots/detail.png) | ![A day selected on the price chart](docs/screenshots/price-chart.png) | ![Event tips](docs/screenshots/ai-tips.png) |

The price chart is illustrative: the feed gives only a minimum and a maximum price per event, so the chart draws a rise from one to the other over the week before the event, and the screen says so.

## Beyond the course project

The course project asked for the three tabs, the networking layer, SwiftData saving, the chart, the AI tips and localization. On top of that I added:

- the Sort and Filter menu, with the logic in the view model and `EventSortOrder`, where ties keep the feed's order;
- a Share button on the detail screen;
- the save toggle moved into `SavedEvents`, so it can be tested against an in-memory SwiftData store;
- unit tests for decoding, formatting, the price trend, city search, category filter, sorting and saving, plus one UI test that walks every screen;
- a GitHub Actions workflow that builds and tests on a macOS runner on every push and saves the screenshots above;
- the Xcode project generated from a small XcodeGen spec.

## Structure

| Folder | What is in it |
|---|---|
| `LocalEventsExplorer/App` | The app entry point and the SwiftData model container |
| `LocalEventsExplorer/Models` | `Event` and `EventsResponse` (the Codable feed), `SavedEvent` (SwiftData `@Model`), `EventTip` (`@Generable`), `EventSortOrder` |
| `LocalEventsExplorer/Services` | `EventsService` (`URLSession`, async/await, a status check, JSON decoding) and `SavedEvents` (save, unsave, is saved) |
| `LocalEventsExplorer/ViewModels` | `EventsViewModel` (`@Observable`): loading, errors, city search, category filter, sort order |
| `LocalEventsExplorer/Views` | `EventCard`, the map, the saved list and the detail screen; `ContentView.swift` holds the tabs and the Events grid |
| `LocalEventsExplorer/Resources` | `Localizable.xcstrings`, the String Catalog |
| `LocalEventsExplorerTests` | Swift Testing unit tests |
| `LocalEventsExplorerUITests` | One XCUITest that goes through every screen and saves screenshots |

## Tests

On the last CI run: 12 unit tests in 4 suites and 1 UI test, all passing.

- **Models:** the feed decodes through its `CodingKeys`, dates parse, prices format as a range, `SavedEvent` keeps its values, and the price trend has seven rising points.
- **Events view model:** city search ignores case and spaces, the hosted feed loads (this one needs the network), and a failed request sets the error message.
- **Sort and filter:** categories are listed once and in order, a category combines with the city search, events sort by date or price, and ties keep the feed's order.
- **Saving events:** a toggle saves an event once with its details, and a second toggle removes it (in-memory SwiftData store).
- **UI test:** search, save, the three map styles, My Location, the saved list, the detail screen, the chart selection, the AI tips, the saved search, swipe to delete, and a relaunch that keeps the saved events.

## Building

You need Xcode 26 and the iOS 26 SDK. Open `LocalEventsExplorer.xcodeproj` and run on an iPhone simulator; for the map's My Location, set the simulator's location (Features > Location).

The project is generated from `project.yml` with [XcodeGen](https://github.com/yonaskolb/XcodeGen); after you change `project.yml` or add a file, run `xcodegen generate`.

The GitHub Actions workflow runs on a `macos-26` runner. It generates the project, boots an iPhone 16 simulator located in Dallas, runs the unit and UI tests, exports the localizations, and uploads the screenshots, the logs and the generated project.

## Credits

It was built as the final project of IBM's *Creating iOS Apps Using Swift* course on Coursera. The events are the course's sample feed (`events.json`, 20 events in Texas), loaded from the course's hosted copy.

## License

MIT. See `LICENSE`.
