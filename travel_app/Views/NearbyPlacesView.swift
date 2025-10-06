import SwiftUI
import CoreLocation
import MapKit
import SDWebImageSwiftUI

struct NearbyPlacesView: View {
    @ObservedObject var viewModel: PlaceViewModel
    var userLocation: CLLocation

    // MARK: - UserDefaults
    @State private var radius = UserPreferences.shared.getRadius()
    @State private var mapStyle = UserPreferences.shared.getMapStyle()
    @State private var showingRadiusPicker = false
    @State private var showingMapStylePicker = false

    var body: some View {
        ScrollView {
            LazyVStack(spacing: 15) {
                ForEach(viewModel.places, id: \.id) { place in
                    NavigationLink(destination: PlaceDetailView(place: place)) {
                        PlaceCardView(place: place, userLocation: userLocation)
                            .padding(.horizontal)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.top)
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle("Nearby Places")
        .toolbar {
            ToolbarItemGroup(placement: .navigationBarTrailing) {
                // Radius button
                Button {
                    showingRadiusPicker.toggle()
                } label: {
                    Label("\(radius / 1000)km", systemImage: "location.circle")
                }

                //  Map style button
                Button {
                    showingMapStylePicker.toggle()
                } label: {
                    Label("", systemImage: "map")
                }
            }
        }
        .onAppear {
            let radius = UserPreferences.shared.getRadius()
            viewModel.fetchNearbyPlaces(
                lat: userLocation.coordinate.latitude,
                lon: userLocation.coordinate.longitude,
                radius: radius
            )
        }

        // Radius Picker Sheet
        .sheet(isPresented: $showingRadiusPicker) {
            VStack(spacing: 20) {
                Text("Search Radius")
                    .font(.headline)
                Slider(value: Binding(
                    get: { Double(radius) },
                    set: { newValue in
                        radius = Int(newValue)
                        UserPreferences.shared.saveRadius(radius)
                    }
                ), in: 500...8000, step: 500)
                Text("\(radius) meters")
                    .font(.subheadline)
                    .foregroundColor(.gray)
                Button("Apply") {
                    showingRadiusPicker = false
                    viewModel.fetchNearbyPlaces(
                        lat: userLocation.coordinate.latitude,
                        lon: userLocation.coordinate.longitude,
                        radius: radius
                    )
                }
                .buttonStyle(.borderedProminent)
                .padding(.top)
            }
            .padding()
            .presentationDetents([.fraction(0.3)])
        }

        // Map Style Picker Sheet
        .sheet(isPresented: $showingMapStylePicker) {
            VStack(spacing: 25) {
                Text("Map Style")
                    .font(.headline)

                Picker("Map Style", selection: $mapStyle) {
                    Text("Standard").tag("standard")
                    Text("Satellite").tag("satellite")
                    Text("Hybrid").tag("hybrid")
                }
                .pickerStyle(.segmented)

                Button("Save") {
                    UserPreferences.shared.saveMapStyle(mapStyle)
                    showingMapStylePicker = false
                }
                .buttonStyle(.borderedProminent)
            }
            .padding()
            .presentationDetents([.fraction(0.25)])
        }
    }
}

// PlaceCardView
struct PlaceCardView: View {
    var place: GooglePlace
    var userLocation: CLLocation

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            // MARK: - Using SDWebImageSwiftUI
            if let photoURL = place.photoURL() {
                WebImage(url: photoURL)
                    .resizable()
                    .indicator(.activity) // 🔄 Spinner while loading
                    .transition(.fade(duration: 0.3))
                    .scaledToFill()
                    .frame(height: 180)
                    .frame(maxWidth: .infinity)
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                    .shadow(radius: 4)
            } else {
                Image(systemName: "photo.on.rectangle.angled")
                    .resizable()
                    .scaledToFit()
                    .frame(height: 180)
                    .frame(maxWidth: .infinity)
                    .foregroundColor(.gray)
                    .clipShape(RoundedRectangle(cornerRadius: 16))
            }

            VStack(alignment: .leading, spacing: 5) {
                Text(place.name)
                    .font(.headline)
                    .lineLimit(2)

                HStack {
                    Image(systemName: categoryIcon(for: place.name))
                        .foregroundColor(.blue)
                    Text(place.address)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .lineLimit(2)
                }

                HStack(spacing: 6) {
                    if let rating = place.rating {
                        HStack(spacing: 2) {
                            ForEach(0..<5) { index in
                                Image(systemName: index < Int(rating.rounded()) ? "star.fill" : "star")
                                    .foregroundColor(.yellow)
                                    .font(.caption)
                            }
                        }
                        Text(String(format: "%.1f", rating))
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }

                    Spacer()

                    Text(distanceText(to: place))
                        .font(.subheadline)
                        .foregroundColor(.gray)
                }
            }
        }
        .padding()
        .background(Color.white)
        .cornerRadius(16)
        .shadow(color: Color.black.opacity(0.1), radius: 6, x: 0, y: 3)
    }

    private func distanceText(to place: GooglePlace) -> String {
        let placeLocation = CLLocation(latitude: place.latitude, longitude: place.longitude)
        let distance = userLocation.distance(from: placeLocation) / 1000
        return String(format: "%.1f km away", distance)
    }

    private func categoryIcon(for name: String) -> String {
        let lower = name.lowercased()
        if lower.contains("museum") { return "building.columns" }
        if lower.contains("park") { return "leaf" }
        if lower.contains("restaurant") { return "fork.knife" }
        if lower.contains("cafe") { return "cup.and.saucer" }
        if lower.contains("hotel") { return "bed.double" }
        if lower.contains("beach") { return "beach.umbrella" }
        return "mappin.and.ellipse"
    }
}

// Google Photo URL helper
extension GooglePlace {
    func photoURL() -> URL? {
        guard let ref = photoReference else { return nil }
        let apiKey = "AIzaSyCa3gCMQcOTmyRKf8J2C-1BvYmQbuPgiYA"
        let urlString = "https://maps.googleapis.com/maps/api/place/photo?maxwidth=400&photo_reference=\(ref)&key=\(apiKey)"
        return URL(string: urlString)
    }
}

