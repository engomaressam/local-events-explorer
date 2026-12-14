import Foundation
import Observation

/// State and logic for the Events tab: loading the feed, filtering by city, errors.
/// Animation state stays in the views.
@MainActor
@Observable
class EventsViewModel {

    var citySearchText = ""

    var events: [Event] = []

    var isLoading = false

    var errorMessage: String?

    @ObservationIgnored
    private let eventsService: EventsService

    /// Pass a service only to point the view model at another feed, as the tests do.
    init(eventsService: EventsService? = nil) {
        self.eventsService = eventsService ?? EventsService()
    }

    /// Events whose city contains the search text, ignoring case and accents.
    var filteredEvents: [Event] {

        let trimmedSearch = citySearchText.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        if trimmedSearch.isEmpty {

            return events
        }

        return events.filter {

            $0.city.localizedCaseInsensitiveContains(trimmedSearch)
        }
    }

    func loadEvents() async {

        isLoading = true

        errorMessage = nil

        do {

            let fetchedEvents = try await eventsService.fetchEvents()

            self.events = fetchedEvents

        } catch {

            errorMessage = String(localized: "Couldn't load events. Check your connection and tap Retry.")
        }

        isLoading = false
    }
}
