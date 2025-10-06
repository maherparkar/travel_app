import SwiftUI
import MapKit

// Displays an interactive map view with annotations for each nearby place.
struct MapView: View {
    
    // Observes the PlaceViewModel to access the list of nearby places.
    @ObservedObject var viewModel: PlaceViewModel
    
    // The visible region on the map (center coordinate and zoom level).
    @State private var region = MKCoordinateRegion(
        center: CLLocationCoordinate2D(latitude: 0, longitude: 0),
        span: MKCoordinateSpan(latitudeDelta: 0.05, longitudeDelta: 0.05)
    )

    var body: some View {
        ZStack {
            // If no places are loaded yet, show a loading spinner.
            if viewModel.places.isEmpty {
                ProgressView("Loading nearby places…")
            } else {
                // Display the map with annotations for each place.
                Map(coordinateRegion: $region, annotationItems: viewModel.places) { place in
                    MapAnnotation(
                        coordinate: CLLocationCoordinate2D(
                            latitude: place.latitude,
                            longitude: place.longitude
                        )
                    ) {
                        VStack {
                            // Red map pin icon for each place.
                            Image(systemName: "mappin.circle.fill")
                                .font(.title)
                                .foregroundColor(.red)
                            // Display the name of the place below the pin.
                            Text(place.name)
                                .font(.caption)
                                .fixedSize()
                        }
                    }
                }
                // When the view appears, center the map on the first place found.
                .onAppear {
                    if let first = viewModel.places.first {
                        region.center = CLLocationCoordinate2D(
                            latitude: first.latitude,
                            longitude: first.longitude
                        )
                    }
                }
            }
        }
        // Sets the navigation title for the screen.
        .navigationTitle("Nearby Map")
    }
}
