import SwiftUI
import SwiftData

struct ContentView: View {

    @Environment(\.modelContext)
    private var context

    @Query
    private var savedEvents: [SavedEvent]

    @State private var viewModel = EventsViewModel()

    @State private var animateCards = false

    @FocusState private var isCityFieldFocused: Bool

    private let columns = [

        GridItem(.adaptive(minimum: 160), spacing: 16)
    ]

    var body: some View {

        TabView {

            Tab("Events", systemImage: "calendar") {

                NavigationStack {

                    eventsDashboard
                        .navigationTitle("Events")
                        .toolbar {

                            ToolbarItem(placement: .topBarTrailing) {

                                sortAndFilterMenu
                            }
                        }
                }
            }

            Tab("Map", systemImage: "map") {

                EventsMapView(
                    events: viewModel.filteredEvents
                )
            }

            Tab("Saved", systemImage: "heart") {

                SavedEventsView()
            }
        }
        .task {

            // Show every event on first launch; the search narrows them down.
            if viewModel.events.isEmpty {

                await loadEventsWithAnimation()
            }
        }
    }

    // MARK: - Events tab

    private var eventsDashboard: some View {

        ScrollView {

            VStack(
                alignment: .leading,
                spacing: 20
            ) {

                HStack(spacing: 12) {

                    TextField(
                        "Enter city (e.g., Dallas)",
                        text: $viewModel.citySearchText
                    )
                    .textFieldStyle(.roundedBorder)
                    .textInputAutocapitalization(.words)
                    .autocorrectionDisabled()
                    .submitLabel(.search)
                    .focused($isCityFieldFocused)
                    .onSubmit {

                        Task {

                            await loadEventsWithAnimation()
                        }
                    }

                    Button("Find Events") {

                        isCityFieldFocused = false

                        Task {

                            await loadEventsWithAnimation()
                        }
                    }
                    .buttonStyle(.borderedProminent)
                    .disabled(viewModel.isLoading)
                }

                if viewModel.isLoading {

                    ProgressView("Loading events...")
                        .frame(maxWidth: .infinity)
                        .padding()
                        .transition(.opacity)
                }

                if let errorMessage = viewModel.errorMessage {

                    VStack(spacing: 12) {

                        Label(errorMessage, systemImage: "wifi.exclamationmark")
                            .multilineTextAlignment(.center)

                        Button("Retry") {

                            Task {

                                await loadEventsWithAnimation()
                            }
                        }
                        .buttonStyle(.bordered)
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(.red.opacity(0.1), in: RoundedRectangle(cornerRadius: 16))
                    .transition(
                        .move(edge: .bottom)
                        .combined(with: .opacity)
                    )
                }

                if !viewModel.isLoading && viewModel.errorMessage == nil && !viewModel.events.isEmpty {

                    resultsSummary
                }

                LazyVGrid(
                    columns: columns,
                    spacing: 16
                ) {

                    ForEach(
                        Array(viewModel.filteredEvents.enumerated()),
                        id: \.element.id
                    ) { index, event in

                        EventCard(
                            event: event,
                            isSaved: isSaved(event)
                        ) {

                            toggleSave(for: event)
                        }
                        .opacity(
                            animateCards ? 1 : 0
                        )
                        .offset(
                            y: animateCards ? 0 : 60
                        )
                        .animation(
                            .easeInOut(duration: 0.7)
                                .delay(Double(index) * 0.08),
                            value: animateCards
                        )
                    }
                }
            }
            .padding()
            .animation(.default, value: viewModel.isLoading)
            .animation(.default, value: viewModel.errorMessage)
        }
        .scrollDismissesKeyboard(.immediately)
    }

    // MARK: - Sort and filter

    private var sortAndFilterMenu: some View {

        Menu {

            Section("Sort") {

                Picker("Sort", selection: $viewModel.sortOrder) {

                    ForEach(EventSortOrder.allCases) { order in

                        Text(order.title).tag(order)
                    }
                }
            }

            Section("Category") {

                Picker("Category", selection: $viewModel.selectedCategory) {

                    Text("All categories").tag(String?.none)

                    ForEach(viewModel.categories, id: \.self) { category in

                        Text(category).tag(String?.some(category))
                    }
                }
            }

        } label: {

            Image(
                systemName: viewModel.selectedCategory == nil
                    ? "line.3.horizontal.decrease.circle"
                    : "line.3.horizontal.decrease.circle.fill"
            )
        }
        .accessibilityLabel("Sort and filter")
    }

    @ViewBuilder
    private var resultsSummary: some View {

        let city = viewModel.citySearchText.trimmingCharacters(in: .whitespacesAndNewlines)
        let count = viewModel.filteredEvents.count

        if count == 0 && city.isEmpty {

            ContentUnavailableView(
                "No events in this category",
                systemImage: "line.3.horizontal.decrease.circle",
                description: Text("Pick All categories in the Sort and Filter menu.")
            )

        } else if count == 0 {

            ContentUnavailableView.search(text: city)

        } else if let category = viewModel.selectedCategory, city.isEmpty {

            Text("\(count) \(category) events in Texas")
                .font(.subheadline)
                .foregroundStyle(.secondary)

        } else if city.isEmpty {

            Text("\(count) upcoming events in Texas")
                .font(.subheadline)
                .foregroundStyle(.secondary)

        } else {

            Text("\(count) events in \(city)")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
    }

    // MARK: - Loading

    private func loadEventsWithAnimation() async {

        animateCards = false

        await viewModel.loadEvents()

        try? await Task.sleep(
            for: .milliseconds(150)
        )

        withAnimation(.spring()) {

            animateCards = true
        }
    }

    // MARK: - Save toggle

    private func isSaved(_ event: Event) -> Bool {

        savedEvents.contains { $0.eventID == event.id }
    }

    private func toggleSave(
        for event: Event
    ) {

        SavedEvents.toggle(event, in: context)
    }
}

#Preview {
    ContentView()
        .modelContainer(for: SavedEvent.self, inMemory: true)
}
