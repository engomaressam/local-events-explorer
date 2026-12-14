import Foundation
import Testing
@testable import LocalEventsExplorer

/// Two events in the hosted feed's format (snake_case keys, string ids).
private let sampleJSON = Data("""
{
  "last_updated": "2026-05-08T12:00:00Z",
  "events": [
    {
      "id": "evt_001",
      "name": "Coldplay - Music of the Spheres Tour",
      "category": "Concert",
      "city": "Dallas",
      "venue_name": "American Airlines Center",
      "event_date": "2026-06-14T20:00:00Z",
      "latitude": 32.7905,
      "longitude": -96.8103,
      "price_min": 89.0,
      "price_max": 245.0
    },
    {
      "id": "evt_013",
      "name": "Houston Rockets vs Golden State Warriors",
      "category": "Sports",
      "city": "Houston",
      "venue_name": "Toyota Center",
      "event_date": "2026-06-18T19:00:00Z",
      "latitude": 29.7508,
      "longitude": -95.3621,
      "price_min": 38.0,
      "price_max": 295.0
    }
  ]
}
""".utf8)

@Suite("Models")
struct ModelTests {

    @Test("Event decodes the snake_case keys through CodingKeys")
    func decodesEvents() throws {
        let response = try JSONDecoder().decode(EventsResponse.self, from: sampleJSON)
        #expect(response.events.count == 2)

        let event = try #require(response.events.first)
        #expect(event.id == "evt_001")
        #expect(event.venueName == "American Airlines Center")
        #expect(event.eventDate == "2026-06-14T20:00:00Z")
        #expect(event.priceMin == 89)
        #expect(event.priceMax == 245)
        #expect(event.latitude == 32.7905)
    }

    @Test("Event dates parse and prices format as a range")
    func formatting() throws {
        let event = try #require(try JSONDecoder().decode(EventsResponse.self, from: sampleJSON).events.first)
        #expect(EventFormat.date(from: event.eventDate) != nil)
        #expect(event.priceRange.contains("89"))
        #expect(event.priceRange.contains("245"))
    }

    @Test("SavedEvent keeps every value it is given")
    func savedEventInitializer() {
        let saved = SavedEvent(
            eventID: "evt_003",
            eventName: "Hamilton",
            category: "Theater",
            venue: "Music Hall at Fair Park",
            city: "Dallas",
            latitude: 32.779,
            longitude: -96.7607,
            eventDate: "2026-06-20T19:00:00Z",
            priceMin: 120,
            priceMax: 450
        )
        #expect(saved.eventID == "evt_003")
        #expect(saved.eventName == "Hamilton")
        #expect(saved.venue == "Music Hall at Fair Park")
        #expect(saved.city == "Dallas")
        #expect(saved.priceMax == 450)
        #expect(abs(saved.dateSaved.timeIntervalSinceNow) < 60)
    }

    @Test("The price trend runs from the minimum to the maximum over seven days")
    func priceTrend() {
        let points = PricePoint.trend(min: 89, max: 245, eventDate: "2026-06-14T20:00:00Z")
        #expect(points.count == 7)
        #expect(points.first?.price == 89)
        #expect(points.last?.price == 245)
        #expect(zip(points, points.dropFirst()).allSatisfy { $0.price <= $1.price })
        #expect(Set(points.map(\.day)).count == 7)
    }
}

@Suite("Events view model")
@MainActor
struct EventsViewModelTests {

    @Test("Filtering by city ignores case and surrounding spaces")
    func filtersByCity() throws {
        let viewModel = EventsViewModel()
        viewModel.events = try JSONDecoder().decode(EventsResponse.self, from: sampleJSON).events

        viewModel.citySearchText = ""
        #expect(viewModel.filteredEvents.count == 2)

        viewModel.citySearchText = "  dAlLaS "
        #expect(viewModel.filteredEvents.map(\.id) == ["evt_001"])

        viewModel.citySearchText = "Austin"
        #expect(viewModel.filteredEvents.isEmpty)
    }

    @Test("loadEvents fetches the hosted feed (needs the network)")
    func loadsHostedFeed() async {
        let viewModel = EventsViewModel()
        await viewModel.loadEvents()
        #expect(viewModel.errorMessage == nil)
        #expect(viewModel.isLoading == false)
        #expect(viewModel.events.count == 20)
        #expect(Set(viewModel.events.map(\.city)).contains("Dallas"))
    }

    @Test("A failed request sets the error message and stops loading")
    func reportsErrors() async {
        let viewModel = EventsViewModel(
            eventsService: EventsService(eventsURL: "https://cf-courses-data.s3.us.cloud-object-storage.appdomain.cloud/F3Y3rrlatukAJ_mAJT4a8Q/no-such-file.json")
        )
        await viewModel.loadEvents()
        #expect(viewModel.errorMessage != nil)
        #expect(viewModel.isLoading == false)
        #expect(viewModel.events.isEmpty)
    }
}
