import SwiftUI
import CoreData
import MapKit

struct FavoritesView: View {
    @FetchRequest(
        entity: FavoriteEntity.entity(),
        sortDescriptors: [NSSortDescriptor(keyPath: \FavoriteEntity.dateAdded, ascending: false)]
    ) var favorites: FetchedResults<FavoriteEntity>
    
    @Environment(\.managedObjectContext) private var context
    
    var body: some View {
        NavigationView {
            List {
                ForEach(favorites, id: \.id) { fav in
                    VStack(alignment: .leading, spacing: 10) {
                        
                        // Place Name
                        Text(fav.name ?? "Unknown Place")
                            .font(.headline)
                            .foregroundColor(.primary)
                        
                        //Address
                        Text(fav.location ?? "Unknown Location")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .lineLimit(2)
                        
                        //  Notes (if any)
                        if let notes = fav.notes, !notes.isEmpty {
                            Text(notes)
                                .font(.footnote)
                                .foregroundColor(.gray)
                        }
                        
                        // Directions Button
                        if let location = fav.location {
                            Button(action: {
                                openInMaps(address: location)
                            }) {
                                HStack {
                                    Image(systemName: "map.fill")
                                        .foregroundColor(.white)
                                    Text("Get Directions")
                                        .fontWeight(.semibold)
                                }
                                .padding(.vertical, 8)
                                .frame(maxWidth: .infinity)
                                .background(
                                    LinearGradient(gradient: Gradient(colors: [Color.blue, Color.cyan]),
                                                   startPoint: .leading,
                                                   endPoint: .trailing)
                                )
                                .cornerRadius(10)
                                .shadow(color: Color.blue.opacity(0.3), radius: 4, x: 0, y: 2)
                                .foregroundColor(.white)
                            }
                            .buttonStyle(.plain)
                            .padding(.top, 5)
                        }
                    }
                    .padding(.vertical, 8)
                    .contentShape(Rectangle())
                }
                .onDelete(perform: deleteFavorite)
            }
            .listStyle(InsetGroupedListStyle())
            .navigationTitle("Favorites ❤️")
            .toolbar {
                EditButton()
            }
        }
    }
    
    // Delete Function
    private func deleteFavorite(at offsets: IndexSet) {
        offsets.forEach { index in
            let fav = favorites[index]
            context.delete(fav)
        }
        CoreDataManager.shared.save(context: context)
    }
    
    //Open in Apple Maps
    private func openInMaps(address: String) {
        let encodedAddress = address.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
        if let url = URL(string: "http://maps.apple.com/?daddr=\(encodedAddress)&dirflg=d") {
            UIApplication.shared.open(url)
        }
    }
}

