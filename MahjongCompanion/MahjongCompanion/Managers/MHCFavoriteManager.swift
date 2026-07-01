//
//  MHCFavoriteManager.swift
//  MahjongCompanion
//
//  Business logic for favorites across tiles, patterns and hands.
//

import Foundation
import CoreData

final class MHCFavoriteManager {

    static let shared = MHCFavoriteManager()
    private init() {}

    private let storage = MHCStorageService.shared
    private let entityName = "MHCFavoriteEntity"

    enum Kind: String {
        case tile, pattern, hand
    }

    func isFavorite(type: Kind, targetID: String) -> Bool {
        return fetch(type: type, targetID: targetID) != nil
    }

    @discardableResult
    func toggle(type: Kind, targetID: String) -> Bool {
        if let existing = fetch(type: type, targetID: targetID) {
            storage.delete(existing)
            return false
        } else {
            let fav = MHCFavoriteEntity(context: storage.context)
            fav.id = UUID().uuidString
            fav.type = type.rawValue
            fav.targetID = targetID
            fav.createdAt = Date()
            storage.save()
            return true
        }
    }

    func favoriteTargetIDs(type: Kind) -> [String] {
        return all(type: type).map { $0.targetID }
    }

    func favoriteTiles() -> [MHCTile] {
        return favoriteTargetIDs(type: .tile).compactMap { MHCTileData.tile(for: $0) }
    }

    func favoritePatterns() -> [MHCPattern] {
        return favoriteTargetIDs(type: .pattern).compactMap { MHCPatternData.pattern(for: $0) }
    }

    func count() -> Int {
        return storage.fetch(MHCFavoriteEntity.self, entityName: entityName).count
    }

    // MARK: Private

    private func all(type: Kind) -> [MHCFavoriteEntity] {
        let predicate = NSPredicate(format: "type == %@", type.rawValue)
        let sort = [NSSortDescriptor(key: "createdAt", ascending: false)]
        return storage.fetch(MHCFavoriteEntity.self, entityName: entityName, predicate: predicate, sort: sort)
    }

    private func fetch(type: Kind, targetID: String) -> MHCFavoriteEntity? {
        let predicate = NSPredicate(format: "type == %@ AND targetID == %@", type.rawValue, targetID)
        return storage.fetch(MHCFavoriteEntity.self, entityName: entityName, predicate: predicate).first
    }
}
