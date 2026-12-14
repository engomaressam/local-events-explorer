import Foundation

/// The top level of the hosted events.json response.
struct EventsResponse: Codable {

    let events: [Event]
}
