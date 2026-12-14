import Foundation
import SwiftData

/// An event the user saved. SwiftData keeps it on the device between launches.
@Model
class SavedEvent {

    var eventID: String
    var eventName: String
    var category: String
    var venue: String
    var city: String
    var latitude: Double
    var longitude: Double
    var eventDate: String
    var priceMin: Double
    var priceMax: Double
    var dateSaved: Date

    init(
        eventID: String,
        eventName: String,
        category: String,
        venue: String,
        city: String,
        latitude: Double,
        longitude: Double,
        eventDate: String,
        priceMin: Double,
        priceMax: Double,
        dateSaved: Date = .now
    ) {

        self.eventID = eventID
        self.eventName = eventName
        self.category = category
        self.venue = venue
        self.city = city
        self.latitude = latitude
        self.longitude = longitude
        self.eventDate = eventDate
        self.priceMin = priceMin
        self.priceMax = priceMax
        self.dateSaved = dateSaved
    }
}

extension SavedEvent {

    var formattedDate: String {
        EventFormat.dateText(eventDate)
    }

    var priceRange: String {
        EventFormat.priceRange(min: priceMin, max: priceMax)
    }
}
