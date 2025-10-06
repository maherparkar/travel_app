import Foundation

class UserPreferences {
    static let shared = UserPreferences()
    private let defaults = UserDefaults.standard

    private enum Keys {
        static let radius = "searchRadius"
        static let mapStyle = "mapStyle"
    }

    //Radius
    func saveRadius(_ radius: Int) {
        defaults.set(radius, forKey: Keys.radius)
    }

    func getRadius() -> Int {
        let saved = defaults.integer(forKey: Keys.radius)
        return saved == 0 ? 1000 : saved
    }

    //Map Style
    func saveMapStyle(_ style: String) {
        defaults.set(style, forKey: Keys.mapStyle)
    }

    func getMapStyle() -> String {
        return defaults.string(forKey: Keys.mapStyle) ?? "standard"
    }
}

