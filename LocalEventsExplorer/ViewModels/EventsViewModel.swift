import Foundation
import Observation

/// State and logic for the Events tab: loading the feed, filtering by city, errors.
/// Animation state stays in the views.
@MainActor
@Observable
class EventsViewModel {

    var citySearchText = ""

    /// The category picked in the Sort and Filter menu; nil shows every category.
    var selectedCategory: String?

    var sortOrder: EventSortOrder = .date

    var events: [Event] = []

    var isLoading = false

    var errorMessage: String?

    @ObservationIgnored
    private let eventsService: EventsService

    /// Pass a service only to point the view model at another feed, as the tests do.
    init(eventsService: EventsService? = nil) {
        self.eventsService = eventsService ?? EventsService()
    }

    /// Every category in the feed, in alphabetical order, for the filter menu.
    var categories: [String] {

        Array(Set(events.map(\.category))).sorted()
    }

    /// Events whose city contains the search text (ignoring case and accents) and that are in
    /// the selected category, in the chosen order.
    var filteredEvents: [Event] {

        let trimmedSearch = citySearchText.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        let matching = events.filter { event in

            (trimmedSearch.isEmpty || event.city.localizedCaseInsensitiveContains(trimmedSearch))
                && (selectedCategory == nil || event.category == selectedCategory)
        }

        return sortOrder.sorted(matching)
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
