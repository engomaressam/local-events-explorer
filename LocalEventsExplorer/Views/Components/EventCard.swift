import SwiftUI

/// A reusable card for one event, with a Save toggle.
struct EventCard: View {

    let event: Event

    let isSaved: Bool

    let onSaveTapped: () -> Void

    @ScaledMetric(relativeTo: .body)
    private var cardSpacing: CGFloat = 12

    @ScaledMetric(relativeTo: .body)
    private var minimumCardHeight: CGFloat = 250

    private var categoryColor: Color {
        CategoryStyle.color(for: event.category)
    }

    var body: some View {

        VStack(
            alignment: .leading,
            spacing: cardSpacing
        ) {

            Label(event.category, systemImage: EventFormat.symbol(for: event.category))
                .font(.caption.weight(.semibold))
                .foregroundStyle(categoryColor)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(categoryColor.opacity(0.15), in: Capsule())

            VStack(
                alignment: .leading,
                spacing: 6
            ) {

                Text(event.name)
                    .font(.headline)
                    .lineLimit(3)

                Label(event.venueName, systemImage: "building.2")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)

                Label(event.formattedDate, systemImage: "calendar")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer(minLength: 0)

            Text(event.priceRange)
                .font(.subheadline.weight(.semibold))
                .monospacedDigit()
                .contentTransition(
                    .numericText()
                )

            Button {

                onSaveTapped()

            } label: {

                HStack {

                    Image(
                        systemName:
                            isSaved
                            ? "heart.fill"
                            : "heart"
                    )
                    .contentTransition(.symbolEffect(.replace))

                    isSaved ? Text("Saved") : Text("Save")
                }
                .frame(maxWidth: .infinity)
            }
            .buttonStyle(.bordered)
            .tint(isSaved ? .red : .accentColor)
            .accessibilityLabel(
                isSaved
                ? Text("Remove \(event.name) from saved events")
                : Text("Save \(event.name)")
            )
            .sensoryFeedback(.selection, trigger: isSaved)
        }
        .padding()
        .frame(maxWidth: .infinity, minHeight: minimumCardHeight, alignment: .topLeading)
        .background(.regularMaterial)
        .clipShape(
            RoundedRectangle(
                cornerRadius: 20
            )
        )
    }
}

#Preview {
    EventCard(
        event: Event(
            id: "evt_001",
            name: "Coldplay - Music of the Spheres Tour",
            category: "Concert",
            city: "Dallas",
            venueName: "American Airlines Center",
            latitude: 32.7905,
            longitude: -96.8103,
            eventDate: "2026-06-14T20:00:00Z",
            priceMin: 89,
            priceMax: 245
        ),
        isSaved: false,
        onSaveTapped: {}
    )
    .frame(width: 180)
    .padding()
}
