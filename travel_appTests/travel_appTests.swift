import XCTest
import CoreData
import CloudKit
@testable import travel_app

final class TravelAppTests: XCTestCase {
    
    var persistenceController: PersistenceController!
    var viewContext: NSManagedObjectContext!
    
    override func setUpWithError() throws {
        persistenceController = PersistenceController(inMemory: true)
        viewContext = persistenceController.container.viewContext
    }

    override func tearDownWithError() throws {
        persistenceController = nil
        viewContext = nil
    }

    // MARK: - Core Data Tests
    
    func testAddFavoriteEntity() throws {
        let favorite = FavoriteEntity(context: viewContext)
        favorite.id = UUID()
        favorite.name = "Sydney Opera House"
        favorite.location = "Sydney, Australia"
        favorite.dateAdded = Date()
        favorite.notes = "Iconic landmark"
        
        try viewContext.save()
        
        let fetchRequest = NSFetchRequest<FavoriteEntity>(entityName: "FavoriteEntity")
        let results = try viewContext.fetch(fetchRequest)
        
        XCTAssertEqual(results.count, 1)
        XCTAssertEqual(results.first?.name, "Sydney Opera House")
    }

    func testDeleteFavoriteEntity() throws {
        let favorite = FavoriteEntity(context: viewContext)
        favorite.id = UUID()
        favorite.name = "Bondi Beach"
        favorite.location = "Sydney"
        favorite.dateAdded = Date()
        
        try viewContext.save()
        
        viewContext.delete(favorite)
        try viewContext.save()
        
        let fetchRequest = NSFetchRequest<FavoriteEntity>(entityName: "FavoriteEntity")
        let results = try viewContext.fetch(fetchRequest)
        
        XCTAssertEqual(results.count, 0)
    }
    
    // MARK: - CloudKit Tests
    
    func testFavoritePlaceInitialization() throws {
        let record = CKRecord(recordType: "Favorite")
        record["name"] = "Great Barrier Reef" as NSString
        record["address"] = "Queensland, Australia" as NSString
        record["photoURL"] = "https://example.com/reef.jpg" as NSString
        record["rating"] = 4.8 as NSNumber
        
        let favorite = FavoritePlace(record: record)
        
        XCTAssertEqual(favorite.name, "Great Barrier Reef")
        XCTAssertEqual(favorite.address, "Queensland, Australia")
        XCTAssertEqual(favorite.photoURL, "https://example.com/reef.jpg")
        XCTAssertEqual(favorite.rating, 4.8)
    }
    
    func testUserPreferences() throws {
        UserPreferences.shared.saveRadius(2500)
        UserPreferences.shared.saveMapStyle("satellite")
        
        XCTAssertEqual(UserPreferences.shared.getRadius(), 2500)
        XCTAssertEqual(UserPreferences.shared.getMapStyle(), "satellite")
    }
}

