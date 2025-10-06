//
//  CloudManager.swift
//  travel_app
//
//  Created by Maher Parkar on 6/10/2025.
//


import CloudKit

class CloudManager {
    static let shared = CloudManager()
    private let db = CKContainer.default().publicCloudDatabase

    func uploadFavorite(_ place: Place) {
        let record = CKRecord(recordType: "Favorite")
        record["id"] = place.id
        record["name"] = place.name
        record["address"] = place.address
        db.save(record) { _, error in
            if let error = error {
                print("CloudKit Error: \(error.localizedDescription)")
            } else {
                print("Synced \(place.name) to iCloud")
            }
        }
    }
}
