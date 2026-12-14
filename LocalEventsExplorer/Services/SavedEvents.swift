import Foundation
import SwiftData

/// Saving feed events with SwiftData. The Events grid uses it, and so do the unit tests,
/// with an in-memory store.
enum SavedEvents {

    /// Whether the event is saved.
    static func isSaved(_ event: Event, in context: ModelContext) -> Bool {

        !(matches(for: event, in: context).isEmpty)
    }

    /// Saves the event, or removes it when it is saved already.
    /// Returns true when the event is saved afterwards.
    @discardableResult
    static func toggle(_ event: Event, in context: ModelContext) -> Bool {

        let existing = matches(for: event, in: context)

        if existing.isEmpty {

            context.insert(
                SavedEvent(
                    eventID: event.id,
                    eventName: event.name,
                    category: event.category,
                    venue: event.venueName,
                    city: event.city,
                    latitude: event.latitude,
                    longitude: event.longitude,
                    eventDate: event.eventDate,
                    priceMin: event.priceMin,
                    priceMax: event.priceMax
                )
            )

        } else {

            existing.forEach { context.delete($0) }
        }

        try? context.save()

        return existing.isEmpty
    }

    private static func matches(for event: Event, in context: ModelContext) -> [SavedEvent] {

        let eventID = event.id

        let descriptor = FetchDescriptor<SavedEvent>(
            predicate: #Predicate { $0.eventID == eventID }
        )

        return (try? context.fetch(descriptor)) ?? []
    }
}
