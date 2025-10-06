import Foundation
import CoreLocation

// LocationManager handles location-related tasks such as
// requesting user permissions, tracking live location updates,
// and managing authorization status using CoreLocation.
class LocationManager: NSObject, ObservableObject, CLLocationManagerDelegate {
    
    // Core Location manager instance
    private let manager = CLLocationManager()
    
    // Publishes the user's current location for SwiftUI views to observe
    @Published var userLocation: CLLocation?
    
    // Tracks the current authorization status of location permissions
    @Published var authorizationStatus: CLAuthorizationStatus = .notDetermined
    
    // Initializes the LocationManager and sets up the delegate, accuracy, and permissions
    override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyBest
        manager.requestWhenInUseAuthorization()
        manager.startUpdatingLocation()
    }
    
    // Called whenever the user changes location authorization settings
    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        authorizationStatus = manager.authorizationStatus
        
        // Start location updates only if permission is granted
        if authorizationStatus == .authorizedWhenInUse || authorizationStatus == .authorizedAlways {
            manager.startUpdatingLocation()
        }
    }
    
    // Updates the user's location whenever new location data is available
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let latestLocation = locations.last else { return }
        
        // Ensures UI updates happen on the main thread
        DispatchQueue.main.async {
            self.userLocation = latestLocation
        }
    }
    
    // Handles any errors encountered while fetching the location
    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        print("❌ Location error: \(error.localizedDescription)")
    }
}
