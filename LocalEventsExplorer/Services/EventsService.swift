import Foundation

/// Downloads and decodes the hosted events feed.
final class EventsService {

    /// The course's hosted JSON feed.
    static let hostedEventsURL =
        "https://cf-courses-data.s3.us.cloud-object-storage.appdomain.cloud/F3Y3rrlatukAJ_mAJT4a8Q/events.json"

    private let eventsURL: String

    init(eventsURL: String = EventsService.hostedEventsURL) {
        self.eventsURL = eventsURL
    }

    func fetchEvents() async throws -> [Event] {

        guard let url = URL(string: eventsURL) else {

            throw URLError(.badURL)
        }

        let (data, response) = try await URLSession.shared.data(from: url)

        guard let httpResponse = response as? HTTPURLResponse,
              httpResponse.statusCode == 200 else {

            throw URLError(.badServerResponse)
        }

        let decoder = JSONDecoder()

        let eventsResponse = try decoder.decode(
            EventsResponse.self,
            from: data
        )

        return eventsResponse.events
    }
}
