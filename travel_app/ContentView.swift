//
//  ContentView.swift
//  travel_app
//
//  Created by Maher Parkar on 6/10/2025.
//

import SwiftUI
import CoreData

// The main view displaying a list of favorite places stored in Core Data.
struct ContentView: View {
    // Accesses the Core Data managed object context.
    @Environment(\.managedObjectContext) private var viewContext

    // Fetches all FavoriteEntity records sorted by date added.
    @FetchRequest(
        sortDescriptors: [NSSortDescriptor(keyPath: \FavoriteEntity.dateAdded, ascending: true)],
        animation: .default)
    private var favorites: FetchedResults<FavoriteEntity>

    var body: some View {
        NavigationView {
            // Displays the list of favorite places.
            List {
                ForEach(favorites) { favorite in
                    // Navigation link to a detailed view for each favorite.
                    NavigationLink {
                        VStack(alignment: .leading, spacing: 10) {
                            Text(favorite.name ?? "Unknown Place")
                                .font(.headline)
                            Text(favorite.location ?? "Unknown Location")
                                .font(.subheadline)
                            // Shows the date when the favorite was added.
                            if let date = favorite.dateAdded {
                                Text("Added on \(date, formatter: itemFormatter)")
                                    .font(.caption)
                                    .foregroundColor(.gray)
                            }
                        }
                        .padding()
                    } label: {
                        // Summary view shown in the list.
                        VStack(alignment: .leading) {
                            Text(favorite.name ?? "Unknown Place")
                                .font(.headline)
                            Text(favorite.location ?? "Unknown Location")
                                .font(.subheadline)
                        }
                    }
                }
                // Enables swipe-to-delete for favorites.
                .onDelete(perform: deleteFavorites)
            }
            .toolbar {
                // Edit button for enabling delete mode.
                ToolbarItem(placement: .navigationBarTrailing) {
                    EditButton()
                }
                // Button to manually add a new favorite item.
                ToolbarItem {
                    Button(action: addFavorite) {
                        Label("Add Favorite", systemImage: "plus")
                    }
                }
            }
            // Navigation title for the main screen.
            .navigationTitle("My Favorites")
            
            // Placeholder text shown when no item is selected.
            Text("Select a place")
        }
    }

    // Adds a new favorite place to Core Data.
    private func addFavorite() {
        withAnimation {
            let newFavorite = FavoriteEntity(context: viewContext)
            newFavorite.id = UUID()
            newFavorite.name = "New Place"
            newFavorite.location = "Unknown City"
            newFavorite.dateAdded = Date()

            do {
                try viewContext.save()
            } catch {
                let nsError = error as NSError
                fatalError("Unresolved error \(nsError), \(nsError.userInfo)")
            }
        }
    }

    // Deletes selected favorites from Core Data.
    private func deleteFavorites(offsets: IndexSet) {
        withAnimation {
            offsets.map { favorites[$0] }.forEach(viewContext.delete)

            do {
                try viewContext.save()
            } catch {
                let nsError = error as NSError
                fatalError("Unresolved error \(nsError), \(nsError.userInfo)")
            }
        }
    }
}

// Date formatter for displaying the added date in a readable format.
private let itemFormatter: DateFormatter = {
    let formatter = DateFormatter()
    formatter.dateStyle = .short
    formatter.timeStyle = .medium
    return formatter
}()

// Preview configuration for SwiftUI Canvas.
#Preview {
    ContentView()
        .environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
}
