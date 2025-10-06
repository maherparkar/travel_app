//
//  CoreDataManager.swift
//  travel_app
//
//  Created by Maher Parkar on 6/10/2025.
//

import Foundation
import CoreData

// CoreDataManager handles all local data storage operations using Core Data.
// It manages the persistent container, context saving, and CRUD operations for favorites.
class CoreDataManager {
    
    // Singleton instance for global access throughout the app
    static let shared = CoreDataManager()
    
    // The persistent container manages the Core Data stack and model
    let container: NSPersistentContainer
    
    // Initializes and loads the persistent store
    init() {
        container = NSPersistentContainer(name: "travel_app")
        container.loadPersistentStores { _, error in
            if let error = error {
                print("CoreData load error: \(error.localizedDescription)")
            }
        }
    }
    
    // Saves any changes made to the managed object context
    func save(context: NSManagedObjectContext) {
        do {
            try context.save()
        } catch {
            print("Save error: \(error.localizedDescription)")
        }
    }
    
    // Adds a new favorite place entry into Core Data
    func addFavorite(place: Place, context: NSManagedObjectContext) {
        let fav = FavoriteEntity(context: context)
        fav.id = UUID()
        fav.name = place.name
        fav.location = place.address
        fav.dateAdded = Date()
        save(context: context)
    }
}
