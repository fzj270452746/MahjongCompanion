//
//  MHCHandManager.swift
//  MahjongCompanion
//
//  Business logic for saved hands (the Hand Builder's data model).
//

import Foundation
import CoreData

final class MHCHandManager {

    static let shared = MHCHandManager()
    private init() {}

    private let storage = MHCStorageService.shared
    private let entityName = "MHCHandEntity"

    func allHands() -> [MHCHandEntity] {
        let sort = [NSSortDescriptor(key: "updatedAt", ascending: false)]
        return storage.fetch(MHCHandEntity.self, entityName: entityName, sort: sort)
    }

    func hand(with id: String) -> MHCHandEntity? {
        let predicate = NSPredicate(format: "id == %@", id)
        return storage.fetch(MHCHandEntity.self, entityName: entityName, predicate: predicate).first
    }

    @discardableResult
    func create(title: String, tileCodes: [String], note: String) -> MHCHandEntity {
        let hand = MHCHandEntity(context: storage.context)
        hand.id = UUID().uuidString
        hand.title = title
        hand.tiles = tileCodes.joined(separator: ",")
        hand.note = note
        hand.favorite = false
        let now = Date()
        hand.createdAt = now
        hand.updatedAt = now
        storage.save()
        return hand
    }

    func update(_ hand: MHCHandEntity, title: String, tileCodes: [String], note: String) {
        hand.title = title
        hand.tiles = tileCodes.joined(separator: ",")
        hand.note = note
        hand.updatedAt = Date()
        storage.save()
    }

    @discardableResult
    func duplicate(_ hand: MHCHandEntity) -> MHCHandEntity {
        return create(title: hand.title + " Copy",
                      tileCodes: MHCHandManager.tileCodes(from: hand),
                      note: hand.note)
    }

    func rename(_ hand: MHCHandEntity, to title: String) {
        hand.title = title
        hand.updatedAt = Date()
        storage.save()
    }

    func setFavorite(_ hand: MHCHandEntity, favorite: Bool) {
        hand.favorite = favorite
        hand.updatedAt = Date()
        storage.save()
    }

    func delete(_ hand: MHCHandEntity) {
        storage.delete(hand)
    }

    func favoriteHands() -> [MHCHandEntity] {
        return allHands().filter { $0.favorite }
    }

    static func tileCodes(from hand: MHCHandEntity) -> [String] {
        return hand.tiles.split(separator: ",").map { String($0) }.filter { !$0.isEmpty }
    }
}
