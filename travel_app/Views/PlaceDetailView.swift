//
//  PlaceDetailView.swift
//  travel_app
//
//  Created by Maher Parkar on 6/10/2025.
//

import SwiftUI
import MapKit

struct PlaceDetailView: View {
    let place: GooglePlace
    @Environment(\.managedObjectContext) private var context
    @State private var isFavorite = false
    @State private var isSaving = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                
                // Place Image
                if let photoRef = place.photoReference {
                    AsyncImage(
                        url: URL(
                            string: "https://maps.googleapis.com/maps/api/place/photo?maxwidth=800&photo_reference=\(photoRef)&key=AIzaSyCa3gCMQcOTmyRKf8J2C-1BvYmQbuPgiYA"
                        )
                    ) { phase in
                        switch phase {
                        case .empty:
                            ZStack {
                                Rectangle()
                                    .fill(Color.gray.opacity(0.15))
                                ProgressView()
                            }
                            .frame(height: 250)
                            .cornerRadius(15)
                        case .success(let image):
                            image
                                .resizable()
                                .scaledToFill()
                                .frame(height: 250)
                                .clipped()
                                .cornerRadius(15)
                                .shadow(radius: 5)
                        case .failure:
                            Rectangle()
                                .fill(Color.gray.opacity(0.2))
                                .frame(height: 250)
                                .overlay(
                                    Image(systemName: "photo")
                                        .font(.largeTitle)
                                        .foregroundColor(.gray)
                                )
                                .cornerRadius(15)
                        @unknown default:
                            EmptyView()
                        }
                    }
                } else {
                    Rectangle()
                        .fill(Color.gray.opacity(0.2))
                        .frame(height: 250)
                        .overlay(
                            Image(systemName: "photo")
                                .font(.largeTitle)
                                .foregroundColor(.gray)
                        )
                        .cornerRadius(15)
                }

                // Place Info
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text(place.name)
                            .font(.title2)
                            .bold()
                            .lineLimit(2)

                        Spacer()

                        Button {
                            addToFavorites()
                        } label: {
                            Image(systemName: isFavorite ? "heart.fill" : "heart")
                                .foregroundColor(.red)
                                .font(.title2)
                                .scaleEffect(isFavorite ? 1.2 : 1.0)
                                .animation(.spring(), value: isFavorite)
                        }
                        .disabled(isFavorite || isSaving)
                    }

                    if let rating = place.rating {
                        HStack(spacing: 4) {
                            ForEach(0..<5) { index in
                                Image(systemName: index < Int(rating.rounded()) ? "star.fill" : "star")
                                    .foregroundColor(.yellow)
                            }
                            Text(String(format: "%.1f", rating))
                                .foregroundColor(.secondary)
                                .font(.subheadline)
                        }
                    }

                    Text(place.address)
                        .font(.subheadline)
                        .foregroundColor(.gray)
                }
                .padding(.horizontal)

                Divider()

                // Map Section
                VStack(alignment: .leading, spacing: 10) {
                    Text("Location")
                        .font(.headline)
                        .padding(.horizontal)

                    Map(coordinateRegion: .constant(
                        MKCoordinateRegion(
                            center: CLLocationCoordinate2D(latitude: place.latitude, longitude: place.longitude),
                            span: MKCoordinateSpan(latitudeDelta: 0.01, longitudeDelta: 0.01)
                        )),
                        annotationItems: [place]
                    ) { place in
                        MapMarker(
                            coordinate: CLLocationCoordinate2D(latitude: place.latitude, longitude: place.longitude),
                            tint: .blue
                        )
                    }
                    .frame(height: 250)
                    .cornerRadius(15)
                    .padding(.horizontal)
                    .shadow(radius: 3)
                }

                // Add to Favorites Button
                Button(action: addToFavorites) {
                    HStack {
                        Image(systemName: isFavorite ? "heart.fill" : "heart")
                            .scaleEffect(isFavorite ? 1.2 : 1.0)
                            .foregroundColor(.white)
                            .animation(.spring(), value: isFavorite)
                        Text(isFavorite ? "Added to Favorites" : (isSaving ? "Saving..." : "Add to Favorites"))
                            .bold()
                    }
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(isFavorite ? Color.green : Color.blue)
                    .cornerRadius(12)
                    .foregroundColor(.white)
                    .shadow(radius: 4)
                    .padding(.horizontal)
                }
                .disabled(isFavorite || isSaving)

                Spacer()
            }
            .padding(.vertical)
        }
        .navigationTitle(place.name)
        .navigationBarTitleDisplayMode(.inline)
    }

    //  Core Data Integration
 
    private func addToFavorites() {
        isSaving = true

        // ✅ Create a Place object using your full model
        let newPlace = Place(
            placeId: place.id,
            name: place.name,
            address: place.address,
            latitude: place.latitude,
            longitude: place.longitude,
            photoReference: place.photoReference
        )

        CoreDataManager.shared.addFavorite(place: newPlace, context: context)

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
            isSaving = false
            isFavorite = true
        }
    }

}
