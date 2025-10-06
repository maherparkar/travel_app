import SwiftUI
import CoreLocation
import MapKit

struct HomeView: View {
    @StateObject private var locationManager = LocationManager()
    @StateObject private var placeViewModel = PlaceViewModel()
    @State private var searchRadius = Double(UserPreferences.shared.getRadius())

    var body: some View {
        NavigationStack {
            VStack {
                // Radius Selector
                VStack(spacing: 10) {
                    HStack {
                        Text("Search Radius: \(String(format: "%.1f", searchRadius / 1000)) km")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                        Spacer()
                    }

                    Slider(value: $searchRadius, in: 1000...20000, step: 1000) {
                        Text("Radius")
                    } minimumValueLabel: {
                        Text("1 km")
                    } maximumValueLabel: {
                        Text("200 km")
                    }
                    .onChange(of: searchRadius) { newValue in
                        UserPreferences.shared.saveRadius(Int(newValue))
                        if let loc = locationManager.userLocation {
                            placeViewModel.fetchNearbyPlaces(
                                lat: loc.coordinate.latitude,
                                lon: loc.coordinate.longitude,
                                radius: Int(newValue)
                            )
                        }
                    }
                }
                .padding(.horizontal)
                .padding(.top)

                Divider()

                // Nearby Places List
                if let location = locationManager.userLocation {
                    NearbyPlacesView(viewModel: placeViewModel, userLocation: location)
                } else {
                    VStack(spacing: 10) {
                        ProgressView()
                        Text("Fetching your location...")
                            .font(.subheadline)
                            .foregroundColor(.gray)
                    }
                    .padding(.top, 40)
                }
            }
            .navigationTitle("Nearby Places")
            .onAppear {
                if let loc = locationManager.userLocation {
                    placeViewModel.fetchNearbyPlaces(
                        lat: loc.coordinate.latitude,
                        lon: loc.coordinate.longitude,
                        radius: Int(searchRadius)
                    )
                }
            }
        }
    }
}
