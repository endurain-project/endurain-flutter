import Foundation

// The activity types the start screen lists first follow the phone's
// favorites (the Dart `FavoriteActivityTypes`), pinned by
// test/fixtures/favorite_activity_type_vectors.json.

extension WatchActivityType {
    /// How many types the start screen lists first
    /// (`FavoriteActivityTypes.count`).
    static let favoriteCount = 4

    /// The favorites until the phone sends its own
    /// (`FavoriteActivityTypes.defaults`).
    static let defaultFavorites: [WatchActivityType] = [.run, .ride, .walk, .hike]

    /// The favorites in the phone's [payload]
    /// (`WatchProtocol.keyFavoriteActivityTypes`): the types it names, in
    /// order and each once, at most [favoriteCount], then the
    /// [defaultFavorites] not already listed up to [favoriteCount]. A missing
    /// payload, or one that is not a JSON array, names none; an entry that is
    /// not a known API value is skipped.
    static func favorites(payload: String?) -> [WatchActivityType] {
        let entries = payload?.data(using: .utf8)
            .flatMap { try? JSONSerialization.jsonObject(with: $0) } as? [Any] ?? []
        var types: [WatchActivityType] = []
        for case let value as String in entries {
            if let type = WatchActivityType(rawValue: value), !types.contains(type), types.count < favoriteCount {
                types.append(type)
            }
        }
        for type in defaultFavorites where types.count < favoriteCount && !types.contains(type) {
            types.append(type)
        }
        return types
    }
}
