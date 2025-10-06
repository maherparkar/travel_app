import Foundation

struct Place: Identifiable, Codable {
    var id: String { placeId }
    let placeId: String
    let name: String
    let address: String?
    let latitude: Double
    let longitude: Double
    let photoReference: String?  // 🆕 Added for Google photo support
}

