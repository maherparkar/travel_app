//
//  FavoritePlace.swift
//  travel_app
//
//  Created by Maher Parkar on 6/10/2025.
//

import Foundation
import CloudKit

// This struct represents a user's favorite place stored in CloudKit.
struct FavoritePlace: Identifiable {
    // Unique identifier for each record retrieved from CloudKit.
    let id: CKRecord.ID
    
    // Basic place information.
    let name: String            // Name of the place
    let address: String         // Address or location description
    let photoURL: String        // URL string pointing to the photo of the place
    let rating: Double?         // Optional rating value for the place
    
    // Initializes a FavoritePlace object using a CloudKit record.
    // Extracts values safely with default fallbacks in case any field is missing.
    init(record: CKRecord) {
        self.id = record.recordID
        self.name = record["name"] as? String ?? "Unknown"
        self.address = record["address"] as? String ?? "No address"
        self.photoURL = record["photoURL"] as? String ?? ""
        self.rating = record["rating"] as? Double
    }
}
