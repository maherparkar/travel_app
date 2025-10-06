//
//  func.swift
//  travel_app
//
//  Created by Maher Parkar on 6/10/2025.
//


//
//  FavoriteEntity+CoreDataProperties.swift
//  travel_app
//
//  Created by Maher Parkar on 6/10/2025.
//

import Foundation
import CoreData

// Extension that defines the properties and fetch request for the FavoriteEntity Core Data model.
extension FavoriteEntity {

    // Fetch request to retrieve FavoriteEntity records from Core Data.
    @nonobjc public class func fetchRequest() -> NSFetchRequest<FavoriteEntity> {
        return NSFetchRequest<FavoriteEntity>(entityName: "FavoriteEntity")
    }

    // Unique identifier for each favorite place.
    @NSManaged public var id: UUID?
    
    // Name of the favorite place.
    @NSManaged public var name: String?
    
    // Location or address of the favorite place.
    @NSManaged public var location: String?
    
    // Optional user notes about the favorite place.
    @NSManaged public var notes: String?
    
    // Date when the favorite place was added to Core Data.
    @NSManaged public var dateAdded: Date?
}

// Conformance to Identifiable allows SwiftUI to use FavoriteEntity in lists.
extension FavoriteEntity: Identifiable { }
