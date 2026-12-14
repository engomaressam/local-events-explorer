import Foundation

/// One event from the hosted events.json feed.
struct Event: Codable, Identifiable, Hashable {

    let id: String
    let name: String
    let category: String
    let city: String
    let venueName: String
    let latitude: Double
    let longitude: Double
    let eventDate: String
    let priceMin: Double
    let priceMax: Double

    enum CodingKeys: String, CodingKey {

        case id
        case name
        case category
        case city
        case venueName = "venue_name"
        case latitude
        case longitude
        case eventDate = "event_date"
        case priceMin = "price_min"
        case priceMax = "price_max"
    }
}

extension Event {

    /// The event date shown in the user's locale, for example "Jun 14, 2026 at 8:00 PM".
    var formattedDate: String {
        EventFormat.dateText(eventDate)
    }

    /// The price range, for example "$89 - $245".
    var priceRange: String {
        EventFormat.priceRange(min: priceMin, max: priceMax)
    }
}
