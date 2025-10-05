//
//  travel_appApp.swift
//  travel_app
//
//  Created by Maher Parkar on 6/10/2025.
//

import SwiftUI

@main
struct travel_appApp: App {
    let persistenceController = PersistenceController.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
        }
    }
}
