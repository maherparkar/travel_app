import Foundation
import CoreLocation

// ViewModel responsible for handling location updates and fetching nearby places using Google Places API.
class PlaceViewModel: NSObject, ObservableObject, CLLocationManagerDelegate {
    
    // Published array of nearby places — automatically updates the UI when modified.
    @Published var places: [GooglePlace] = []
    
    // Stores the user’s current coordinates.
    @Published var userLocation: CLLocationCoordinate2D?

    // Core Location manager instance for tracking the user’s location.
    private let locationManager = CLLocationManager()

    override init() {
        super.init()
        // Set up location manager configuration.
        locationManager.delegate = self
        locationManager.desiredAccuracy = kCLLocationAccuracyBest
        // Request permission to access location when app is in use.
        locationManager.requestWhenInUseAuthorization()
        // Begin receiving location updates.
        locationManager.startUpdatingLocation()
    }

    // Delegate method triggered when new location data is available.
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let location = locations.first else { return }
        // Save user's coordinates.
        userLocation = location.coordinate
        // Fetch nearby places around the current location.
        fetchNearbyPlaces(lat: location.coordinate.latitude, lon: location.coordinate.longitude)
        // Stop further updates to conserve battery.
        locationManager.stopUpdatingLocation()
    }

    // Fetches nearby places from the Google Places API based on latitude, longitude, and radius.
    func fetchNearbyPlaces(lat: Double, lon: Double, radius: Int = 1000) {
        // Google Places API key and endpoint setup.
        let apiKey = "AIzaSyCa3gCMQcOTmyRKf8J2C-1BvYmQbuPgiYA"
        let urlString = "https://maps.googleapis.com/maps/api/place/nearbysearch/json?location=\(lat),\(lon)&radius=\(radius)&type=tourist_attraction|park|restaurant|cafe&key=\(apiKey)"
        
        guard let url = URL(string: urlString) else { return }
        
        // Perform the API request asynchronously.
        URLSession.shared.dataTask(with: url) { data, _, error in
            if let error = error {
                print("❌ API Error:", error.localizedDescription)
                return
            }
            
            guard let data = data else { return }
            do {
                // Decode the JSON response into the GooglePlacesResponse model.
                let response = try JSONDecoder().decode(GooglePlacesResponse.self, from: data)
                DispatchQueue.main.async {
                    // Map the API response to the app’s GooglePlace model.
                    self.places = response.results.map { result in
                        GooglePlace(
                            id: result.place_id,
                            name: result.name,
                            latitude: result.geometry.location.lat,
                            longitude: result.geometry.location.lng,
                            address: result.vicinity ?? "Unknown address",
                            rating: result.rating,
                            photoReference: result.photos?.first?.photo_reference
                        )
                    }
                }
            } catch {
                print("❌ Decoding Error:", error)
            }
        }.resume()
    }
}
