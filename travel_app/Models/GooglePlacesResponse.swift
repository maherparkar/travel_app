//
//  GooglePlacesResponse.swift
//  travel_app
//
//  Created by Maher Parkar on 6/10/2025.
//

import Foundation

// Represents the overall response received from the Google Places API.
// It contains an array of place results.
struct GooglePlacesResponse: Codable {
    let results: [GooglePlaceResult]
}

// Represents a single place result from the Google Places API response.
struct GooglePlaceResult: Codable {
    let place_id: String          // Unique ID assigned by Google
    let name: String              // Name of the place
    let geometry: Geometry        // Location details (latitude & longitude)
    let vicinity: String?         // Optional address or nearby description
    let rating: Double?           // Optional user rating
    let photos: [PhotoInfo]?      // Optional photo information
}

// Contains geographical location details of the place.
struct Geometry: Codable {
    let location: Location        // Latitude and longitude values
}

// Represents geographical coordinates of a place.
struct Location: Codable {
    let lat: Double               // Latitude value
    let lng: Double               // Longitude value
}

// Contains photo reference information for fetching images from the Places API.
struct PhotoInfo: Codable {
    let photo_reference: String   // Google photo reference ID
}

// Application-specific model for representing a simplified place object.
// Used throughout the app for UI and logic instead of the raw API model.
struct GooglePlace: Identifiable {
    let id: String                // Unique identifier
    let name: String              // Place name
    let latitude: Double          // Latitude coordinate
    let longitude: Double         // Longitude coordinate
    let address: String           // Address or vicinity text
    let rating: Double?           // Optional rating value
    let photoReference: String?   // Optional Google photo reference
}
