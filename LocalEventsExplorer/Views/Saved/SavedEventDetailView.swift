import SwiftUI
import SwiftData
import Charts
import MapKit
import FoundationModels

/// Details of a saved event: where and when, a ticket price chart and AI tips.
struct SavedEventDetailView: View {

    let event: SavedEvent

    /// The day under the user's finger in the chart.
    @State private var selectedDay: String?

    /// The last day the user picked, so its price stays shown after the finger lifts.
    @State private var pinnedDay: String?

    @State private var isGeneratingTips = false

    @State private var tips: ShownTips?

    private var categoryColor: Color {
        CategoryStyle.color(for: event.category)
    }

    private var chartData: [PricePoint] {
        PricePoint.trend(min: event.priceMin, max: event.priceMax, eventDate: event.eventDate)
    }

    private var highlightedDay: String? {
        selectedDay ?? pinnedDay
    }

    var body: some View {

        ScrollView {

            VStack(
                alignment: .leading,
                spacing: 24
            ) {

                eventDetails

                priceChart

                aiTips
            }
            .padding()
        }
        .navigationTitle("Event Details")
        .toolbar {

            ToolbarItem(placement: .topBarTrailing) {

                ShareLink(item: shareText) {

                    Label("Share", systemImage: "square.and.arrow.up")
                }
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .onChange(of: selectedDay) { _, newDay in

            if let newDay {

                pinnedDay = newDay
            }
        }
    }

    // MARK: - Event details

    /// The text the Share button sends: name, date, venue and ticket prices.
    private var shareText: String {

        "\(event.eventName): \(event.formattedDate), \(event.venue), \(event.city). Tickets \(event.priceRange)."
    }

    private var eventDetails: some View {

        VStack(alignment: .leading, spacing: 10) {

            Label(event.category, systemImage: EventFormat.symbol(for: event.category))
                .font(.caption.weight(.semibold))
                .foregroundStyle(categoryColor)

            Text(event.eventName)
                .font(.title2.bold())

            Label(event.venue, systemImage: "building.2")

            Label(event.city, systemImage: "mappin.and.ellipse")

            Label(event.formattedDate, systemImage: "calendar")

            Label(event.priceRange, systemImage: "ticket")
                .monospacedDigit()

            Map(
                initialPosition: .region(
                    MKCoordinateRegion(
                        center: CLLocationCoordinate2D(latitude: event.latitude, longitude: event.longitude),
                        span: MKCoordinateSpan(latitudeDelta: 0.02, longitudeDelta: 0.02)
                    )
                )
            ) {

                Marker(
                    event.venue,
                    systemImage: EventFormat.symbol(for: event.category),
                    coordinate: CLLocationCoordinate2D(latitude: event.latitude, longitude: event.longitude)
                )
                .tint(categoryColor)
            }
            .frame(height: 150)
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .allowsHitTesting(false)
        }
        .foregroundStyle(.primary)
    }

    // MARK: - Chart

    private var priceChart: some View {

        VStack(
            alignment: .leading,
            spacing: 12
        ) {

            Text("Ticket Price Trend")
                .font(.title3.bold())

            Text("Illustrative: the price climbs from the listed minimum to the maximum over the week before the event. Tap a day to see its price.")
                .font(.caption)
                .foregroundStyle(.secondary)

            Chart(chartData) { item in

                AreaMark(
                    x: .value("Date", item.day),
                    y: .value("Price", item.price)
                )
                .foregroundStyle(
                    LinearGradient(
                        colors: [categoryColor.opacity(0.35), categoryColor.opacity(0.02)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .interpolationMethod(.catmullRom)

                LineMark(
                    x: .value("Date", item.day),
                    y: .value("Price", item.price)
                )
                .foregroundStyle(categoryColor)
                .interpolationMethod(.catmullRom)
                .symbol(.circle)

                if item.day == highlightedDay {

                    RuleMark(x: .value("Date", item.day))
                        .foregroundStyle(.secondary)
                        .annotation(
                            position: .top,
                            overflowResolution: .init(x: .fit(to: .chart), y: .disabled)
                        ) {

                            VStack(spacing: 2) {

                                Text(item.day)
                                    .font(.caption)
                                    .foregroundStyle(.secondary)

                                Text(item.price, format: .currency(code: "USD").precision(.fractionLength(0)))
                                    .font(.headline)
                                    .monospacedDigit()
                                    .foregroundStyle(.primary)
                            }
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(Color(.systemBackground), in: RoundedRectangle(cornerRadius: 8))
                            .shadow(color: .black.opacity(0.15), radius: 3, y: 1)
                        }
                }
            }
            .chartXSelection(
                value: $selectedDay
            )
            .chartYScale(domain: 0...(event.priceMax * 1.2))
            .chartYAxis {

                AxisMarks { value in

                    AxisGridLine()

                    AxisValueLabel {

                        if let price = value.as(Double.self) {

                            Text(price, format: .currency(code: "USD").precision(.fractionLength(0)))
                        }
                    }
                }
            }
            .frame(height: 230)
        }
        .padding()
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 20))
    }

    // MARK: - AI tips

    private var aiTips: some View {

        VStack(
            alignment: .leading,
            spacing: 16
        ) {

            HStack {

                Text("AI Event Tips")
                    .font(.title3.bold())

                Spacer()

                Button("Generate Tips") {

                    generateTips()
                }
                .buttonStyle(.borderedProminent)
                .disabled(isGeneratingTips)
            }

            if isGeneratingTips {

                ProgressView("Generating tips...")
                    .frame(maxWidth: .infinity)
                    .transition(.opacity)
            }

            if let tips {

                TipRow(title: "What to wear", systemImage: "tshirt", text: tips.outfit)

                TipRow(title: "What to bring", systemImage: "bag", text: tips.item)

                TipRow(title: "When to arrive", systemImage: "clock", text: tips.arrival)

                Text(tips.note)
                    .font(.caption)
                    .foregroundStyle(.secondary)

            } else if !isGeneratingTips {

                Text("Tap Generate Tips for outfit, packing and arrival suggestions for this event.")
                    .foregroundStyle(.secondary)
            }
        }
        .padding()
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 20))
        .animation(.default, value: isGeneratingTips)
    }

    private func generateTips() {

        isGeneratingTips = true

        tips = nil

        Task {

            let newTips: ShownTips

            if SystemLanguageModel.default.isAvailable {

                do {

                    let session = LanguageModelSession(
                        instructions: "You give short, practical advice to people going to live events in Texas."
                    )

                    let response = try await session.respond(
                        to: tipsPrompt,
                        generating: EventTip.self
                    )

                    newTips = ShownTips(
                        outfit: response.content.outfitSuggestion,
                        item: response.content.itemToBring,
                        arrival: response.content.arrivalTip,
                        note: String(localized: "Generated on this device by Apple Intelligence.")
                    )

                } catch {

                    newTips = fallbackTips(
                        note: String(localized: "The on-device model could not answer, so these are suggested tips.")
                    )
                }

            } else {

                // Foundation Models is not available on the Simulator or on devices
                // without Apple Intelligence: show suggested tips instead.
                try? await Task.sleep(
                    for: .seconds(1)
                )

                newTips = fallbackTips(
                    note: String(localized: "Apple Intelligence is not available here (as on the Simulator), so these are suggested tips.")
                )
            }

            withAnimation {

                tips = newTips

                isGeneratingTips = false
            }
        }
    }

    private var tipsPrompt: String {
        """
        Event: \(event.eventName), a \(event.category.lowercased()) event at \(event.venue) in \(event.city), Texas.
        Date: \(event.formattedDate). Tickets: \(event.priceRange).
        Suggest what to wear, one item to bring and when to arrive.
        """
    }

    /// Static tips for each category, used when the on-device model is unavailable.
    private func fallbackTips(note: String) -> ShownTips {

        switch event.category {

        case "Concert":
            return ShownTips(
                outfit: String(localized: "Comfortable layers and shoes you can stand in for a few hours."),
                item: String(localized: "Earplugs, for the seats near the speakers."),
                arrival: String(localized: "Arrive 45 to 60 minutes early to get through security and find your seat."),
                note: note
            )

        case "Sports":
            return ShownTips(
                outfit: String(localized: "Your team's colours and comfortable shoes."),
                item: String(localized: "A clear bag: many arenas only allow clear bags."),
                arrival: String(localized: "Arrive an hour early to catch the warm-ups."),
                note: note
            )

        case "Theater":
            return ShownTips(
                outfit: String(localized: "Smart casual, with a light layer for the air conditioning."),
                item: String(localized: "A light jacket: theatres are often cold."),
                arrival: String(localized: "Be in your seat 20 minutes early; latecomers may wait until the interval."),
                note: note
            )

        case "Comedy":
            return ShownTips(
                outfit: String(localized: "Relaxed smart casual."),
                item: String(localized: "A card for the drinks minimum many clubs have."),
                arrival: String(localized: "Arrive 30 minutes early for better seats."),
                note: note
            )

        case "Festival":
            return ShownTips(
                outfit: String(localized: "Breathable clothes, a hat and sunscreen."),
                item: String(localized: "A refillable water bottle."),
                arrival: String(localized: "Arrive when the gates open to avoid the longest lines."),
                note: note
            )

        default:
            return ShownTips(
                outfit: String(localized: "Comfortable clothes for the venue and the weather."),
                item: String(localized: "Your ticket and a phone charger."),
                arrival: String(localized: "Arrive 30 minutes early."),
                note: note
            )
        }
    }
}

/// One point of the ticket price chart.
struct PricePoint: Identifiable {

    let day: String
    let price: Double

    var id: String { day }

    /// Seven days ending on the event day. The price rises from `min` to `max`,
    /// faster as the event gets closer. Illustrative: the feed only has a min and a max.
    static func trend(min: Double, max: Double, eventDate: String) -> [PricePoint] {

        let steps: [Double] = [0, 0.08, 0.18, 0.3, 0.45, 0.65, 1.0]
        let eventDay = EventFormat.date(from: eventDate)

        return steps.enumerated().map { index, step in

            let label: String

            if let eventDay,
               let day = Calendar.current.date(byAdding: .day, value: index - (steps.count - 1), to: eventDay) {

                label = day.formatted(.dateTime.month(.abbreviated).day())

            } else {

                label = String(localized: "Day \(index + 1)")
            }

            return PricePoint(day: label, price: min + (max - min) * step)
        }
    }
}

/// The three tips on screen, from the model or from the fallback.
private struct ShownTips {

    let outfit: String
    let item: String
    let arrival: String
    let note: String
}

private struct TipRow: View {

    let title: LocalizedStringKey
    let systemImage: String
    let text: String

    var body: some View {

        HStack(alignment: .top, spacing: 12) {

            Image(systemName: systemImage)
                .font(.title3)
                .foregroundStyle(.tint)
                .frame(width: 28)

            VStack(alignment: .leading, spacing: 2) {

                Text(title)
                    .font(.subheadline.weight(.semibold))

                Text(text)
            }
        }
    }
}

#Preview {
    NavigationStack {
        SavedEventDetailView(
            event: SavedEvent(
                eventID: "evt_001",
                eventName: "Coldplay - Music of the Spheres Tour",
                category: "Concert",
                venue: "American Airlines Center",
                city: "Dallas",
                latitude: 32.7905,
                longitude: -96.8103,
                eventDate: "2026-06-14T20:00:00Z",
                priceMin: 89,
                priceMax: 245
            )
        )
    }
    .modelContainer(for: SavedEvent.self, inMemory: true)
}
