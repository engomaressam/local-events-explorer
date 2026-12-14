import Foundation

/// Formatting shared by Event (from the feed) and SavedEvent (from SwiftData).
enum EventFormat {

    /// Parses the feed's ISO 8601 dates, such as "2026-06-14T20:00:00Z".
    static func date(from isoString: String) -> Date? {
        try? Date(isoString, strategy: .iso8601)
    }

    static func dateText(_ isoString: String) -> String {
        guard let date = date(from: isoString) else { return isoString }
        return date.formatted(date: .abbreviated, time: .shortened)
    }

    static func priceRange(min: Double, max: Double) -> String {
        if max == 0 {
            return String(localized: "Free")
        }
        let style = FloatingPointFormatStyle<Double>.Currency(code: "USD").precision(.fractionLength(0))
        return "\(min.formatted(style)) - \(max.formatted(style))"
    }

    /// An SF Symbol for each category in the feed.
    static func symbol(for category: String) -> String {
        switch category {
        case "Concert": "music.mic"
        case "Sports": "sportscourt.fill"
        case "Theater": "theatermasks.fill"
        case "Comedy": "face.smiling.inverse"
        case "Festival": "party.popper.fill"
        default: "star.fill"
        }
    }
}
