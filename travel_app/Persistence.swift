//
//  Persistence.swift
//  travel_app
//
//  Created by Maher Parkar on 6/10/2025.
//

import CoreData

struct PersistenceController {
    static let shared = PersistenceController()

    @MainActor
    static let preview: PersistenceController = {
        let result = PersistenceController(inMemory: true)
        let viewContext = result.container.viewContext

        // Sample preview data
        for i in 0..<5 {
            let newFavorite = FavoriteEntity(context: viewContext)
            newFavorite.id = UUID()
            newFavorite.name = "Sample Place \(i + 1)"
            newFavorite.location = "City \(i + 1)"
            newFavorite.notes = "Preview note"
            newFavorite.dateAdded = Date()
        }

        do {
            try viewContext.save()
        } catch {
            let nsError = error as NSError
            fatalError("Unresolved error \(nsError), \(nsError.userInfo)")
        }
        return result
    }()

    // ❌ Old: NSPersistentCloudKitContainer (requires iCloud)
    // ✅ New: Local-only Core Data container
    let container: NSPersistentContainer

    init(inMemory: Bool = false) {
        container = NSPersistentContainer(name: "travel_app")

        if inMemory {
            container.persistentStoreDescriptions.first!.url = URL(fileURLWithPath: "/dev/null")
        }

        container.loadPersistentStores { (storeDescription, error) in
            if let error = error as NSError? {
                fatalError("Unresolved error \(error), \(error.userInfo)")
            }
        }

        container.viewContext.automaticallyMergesChangesFromParent = true
    }
}

