//
//  SettingsView.swift
//  travel_app
//
//  Created by Maher Parkar on 6/10/2025.
//


import SwiftUI

struct SettingsView: View {
    @AppStorage("mapType") private var mapType = "Standard"

    var body: some View {
        Form {
            Picker("Map Type", selection: $mapType) {
                Text("Standard").tag("Standard")
                Text("Satellite").tag("Satellite")
            }
        }
        .navigationTitle("Settings")
    }
}
