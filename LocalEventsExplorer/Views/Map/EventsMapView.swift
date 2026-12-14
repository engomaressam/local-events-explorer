import SwiftUI
import MapKit

/// The Map tab: one annotation per event, three map styles and a My Location button.
struct EventsMapView: View {

    let events: [Event]

    /// Starts over Texas, where every event in the feed takes place.
    @State private var position = MapCameraPosition.region(
        MKCoordinateRegion(
            center: CLLocationCoordinate2D(latitude: 31.2, longitude: -97.1),
            span: MKCoordinateSpan(latitudeDelta: 5.5, longitudeDelta: 5.5)
        )
    )

    @State private var selectedMapStyle = "Standard"

    @State private var locationManager = CLLocationManager()

    private var currentMapStyle: MapStyle {

        switch selectedMapStyle {

        case "Imagery":
            return .imagery

        case "Hybrid":
            return .hybrid

        default:
            return .standard
        }
    }

    var body: some View {

        NavigationStack {

            VStack(spacing: 12) {

                Picker(
                    "Map Style",
                    selection: $selectedMapStyle
                ) {

                    Text("Standard")
                        .tag("Standard")

                    Text("Imagery")
                        .tag("Imagery")

                    Text("Hybrid")
                        .tag("Hybrid")
                }
                .pickerStyle(.segmented)
                .padding(.horizontal)

                Map(position: $position) {

                    UserAnnotation()

                    ForEach(events) { event in

                        Annotation(
                            event.name,
                            coordinate: CLLocationCoordinate2D(
                                latitude: event.latitude,
                                longitude: event.longitude
                            )
                        ) {

                            EventPin(event: event)
                        }
                    }
                }
                .mapStyle(currentMapStyle)
                .mapControls {

                    MapCompass()
                    MapScaleView()
                }
                .overlay(alignment: .bottomTrailing) {

                    Button {

                        locationManager.requestWhenInUseAuthorization()

                        withAnimation {

                            position = .userLocation(
                                fallback: .automatic
                            )
                        }

                    } label: {

                        Label(
                            "My Location",
                            systemImage: "location.fill"
                        )
                    }
                    .buttonStyle(.borderedProminent)
                    .padding()
                }
                .overlay(alignment: .top) {

                    if events.isEmpty {

                        Text("Find events on the Events tab to see them here.")
                            .font(.footnote)
                            .padding(10)
                            .background(.regularMaterial, in: Capsule())
                            .padding(.top, 8)
                    }
                }
            }
            .navigationTitle("Map")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

/// The marker drawn for one event: category icon, category and price range.
private struct EventPin: View {

    let event: Event

    var body: some View {

        VStack(spacing: 2) {

            Image(systemName: EventFormat.symbol(for: event.category))
                .font(.callout)
                .foregroundStyle(.white)
                .padding(7)
                .background(CategoryStyle.color(for: event.category), in: Circle())
                .overlay(Circle().stroke(.white, lineWidth: 2))

            VStack(spacing: 0) {

                Text(event.category)
                    .font(.caption2.weight(.semibold))

                Text(event.priceRange)
                    .font(.caption2)
                    .monospacedDigit()
            }
            .padding(.horizontal, 6)
            .padding(.vertical, 2)
            .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 6))
        }
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    EventsMapView(events: [
        Event(id: "evt_001", name: "Coldplay - Music of the Spheres Tour", category: "Concert",
              city: "Dallas", venueName: "American Airlines Center", latitude: 32.7905,
              longitude: -96.8103, eventDate: "2026-06-14T20:00:00Z", priceMin: 89, priceMax: 245)
    ])
}
