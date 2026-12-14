import Foundation

/// How the Events tab orders its cards.
enum EventSortOrder: String, CaseIterable, Identifiable {

    /// Soonest event first.
    case date

    /// Cheapest ticket first.
    case price

    var id: Self { self }

    var title: String {

        switch self {

        case .date:
            String(localized: "Soonest first")

        case .price:
            String(localized: "Lowest price first")
        }
    }

    /// A sorted copy. Events that tie keep the feed's order.
    func sorted(_ events: [Event]) -> [Event] {

        events.enumerated().sorted { first, second in

            switch self {

            case .date:
                // The feed's dates are ISO 8601 in UTC, so text order is time order.
                if first.element.eventDate != second.element.eventDate {
                    return first.element.eventDate < second.element.eventDate
                }

            case .price:
                if first.element.priceMin != second.element.priceMin {
                    return first.element.priceMin < second.element.priceMin
                }
            }

            return first.offset < second.offset
        }
        .map(\.element)
    }
}
