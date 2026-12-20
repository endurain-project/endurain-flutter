import XCTest

@testable import EndurainWatch

/// test/fixtures/favorite_activity_type_vectors.json: how the phone's
/// favorite activity types are read, as the Dart and Wear OS tests read
/// them.
final class FavoriteActivityTypesTests: XCTestCase {
    private func types(_ values: Any?) throws -> [WatchActivityType] {
        return try XCTUnwrap(values as? [String]).map { try XCTUnwrap(WatchActivityType(rawValue: $0), $0) }
    }

    func testTheDefaultsAreTheSharedOnes() throws {
        let json = try sharedFixture("favorite_activity_type_vectors.json")
        XCTAssertEqual(WatchActivityType.defaultFavorites, try types(json["defaults"]))
        XCTAssertEqual(WatchActivityType.defaultFavorites.count, WatchActivityType.favoriteCount)
    }

    func testReadsThePayloadsOfTheSharedVectors() throws {
        let json = try sharedFixture("favorite_activity_type_vectors.json")
        for vector in try sharedCases(json, "cases") {
            let name = try XCTUnwrap(vector["name"] as? String)
            XCTAssertEqual(
                WatchActivityType.favorites(payload: vector["payload"] as? String),
                try types(vector["expect"]),
                name
            )
        }
    }
}
