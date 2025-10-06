import SwiftUI

@main
struct travel_appApp: App {
    let persistenceController = PersistenceController.shared

    var body: some Scene {
        WindowGroup {
            TabView {
                HomeView()
                    .tabItem {
                        Label("Home", systemImage: "map")
                    }

                MapView(viewModel: PlaceViewModel())
                    .tabItem {
                        Label("Map", systemImage: "mappin.and.ellipse")
                    }

                FavoritesView()
                    .tabItem {
                        Label("Favorites", systemImage: "heart")
                    }

                SettingsView()
                    .tabItem {
                        Label("Settings", systemImage: "gear")
                    }
            }
            .environment(\.managedObjectContext, persistenceController.container.viewContext)
        }
    }
}
