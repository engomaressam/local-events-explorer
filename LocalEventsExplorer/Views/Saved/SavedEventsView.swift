import SwiftUI
import SwiftData

/// The Saved tab: saved events from SwiftData, searchable, with swipe to delete.
struct SavedEventsView: View {

    @Environment(\.modelContext)
    private var context

    @Query(sort: \SavedEvent.dateSaved, order: .reverse)
    private var savedEvents: [SavedEvent]

    @State private var searchText = ""

    /// Saved events whose name or city contains the search text.
    var filteredEvents: [SavedEvent] {

        let trimmedSearch = searchText.trimmingCharacters(in: .whitespacesAndNewlines)

        guard !trimmedSearch.isEmpty else {

            return savedEvents
        }

        return savedEvents.filter {

            $0.eventName.localizedCaseInsensitiveContains(trimmedSearch)
                || $0.city.localizedCaseInsensitiveContains(trimmedSearch)
        }
    }

    var body: some View {

        NavigationStack {

            List {

                ForEach(filteredEvents) { event in

                    NavigationLink {

                        SavedEventDetailView(event: event)

                    } label: {

                        SavedEventRow(event: event)
                    }
                }
                .onDelete(
                    perform: deleteEvents
                )
            }
            .navigationTitle("Saved")
            .searchable(
                text: $searchText,
                prompt: "Search saved events"
            )
            .overlay {

                if savedEvents.isEmpty {

                    ContentUnavailableView(
                        "No Saved Events",
                        systemImage: "heart",
                        description: Text("Tap Save on an event card and it will appear here.")
                    )

                } else if filteredEvents.isEmpty {

                    ContentUnavailableView.search(text: searchText)
                }
            }
        }
    }

    private func deleteEvents(
        at offsets: IndexSet
    ) {

        for index in offsets {

            context.delete(
                filteredEvents[index]
            )
        }

        try? context.save()
    }
}

/// One row: event name, city and date.
private struct SavedEventRow: View {

    let event: SavedEvent

    var body: some View {

        HStack(spacing: 12) {

            Image(systemName: EventFormat.symbol(for: event.category))
                .font(.title3)
                .foregroundStyle(CategoryStyle.color(for: event.category))
                .frame(width: 32)

            VStack(
                alignment: .leading,
                spacing: 4
            ) {

                Text(event.eventName)
                    .font(.headline)

                Text(event.city)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                Text(event.formattedDate)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 2)
    }
}

#Preview {
    SavedEventsView()
        .modelContainer(for: SavedEvent.self, inMemory: true)
}
