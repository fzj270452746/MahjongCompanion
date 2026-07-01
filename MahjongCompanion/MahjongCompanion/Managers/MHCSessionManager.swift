//
//  MHCSessionManager.swift
//  MahjongCompanion
//
//  Business logic for game session logs.
//

import Foundation
import CoreData

final class MHCSessionManager {

    static let shared = MHCSessionManager()
    private init() {}

    private let storage = MHCStorageService.shared
    private let entityName = "MHCSessionEntity"

    func allSessions() -> [MHCSessionEntity] {
        let sort = [NSSortDescriptor(key: "date", ascending: false)]
        return storage.fetch(MHCSessionEntity.self, entityName: entityName, sort: sort)
    }

    func session(with id: String) -> MHCSessionEntity? {
        let predicate = NSPredicate(format: "id == %@", id)
        return storage.fetch(MHCSessionEntity.self, entityName: entityName, predicate: predicate).first
    }

    @discardableResult
    func create(date: Date, location: String, players: String,
                duration: Int, score: Int, note: String) -> MHCSessionEntity {
        let s = MHCSessionEntity(context: storage.context)
        s.id = UUID().uuidString
        s.date = date
        s.location = location
        s.players = players
        s.duration = Int32(duration)
        s.score = Int32(score)
        s.note = note
        s.createdAt = Date()
        storage.save()
        return s
    }

    func update(_ s: MHCSessionEntity, date: Date, location: String, players: String,
                duration: Int, score: Int, note: String) {
        s.date = date
        s.location = location
        s.players = players
        s.duration = Int32(duration)
        s.score = Int32(score)
        s.note = note
        storage.save()
    }

    func delete(_ s: MHCSessionEntity) {
        storage.delete(s)
    }
}
