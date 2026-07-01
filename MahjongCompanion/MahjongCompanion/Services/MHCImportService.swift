//
//  MHCImportService.swift
//  MahjongCompanion
//
//  Restores a JSON snapshot produced by MHCExportService.
//

import CoreData

final class MHCImportService {

    static let shared = MHCImportService()
    private init() {}

    private let storage = MHCStorageService.shared

    enum ImportResult {
        case success(hands: Int, sessions: Int, practices: Int, favorites: Int)
        case failure(String)
    }

    func importData(_ data: Data, replaceExisting: Bool) -> ImportResult {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        guard let snapshot = try? decoder.decode(MHCExportService.Snapshot.self, from: data) else {
            return .failure("The file is not a valid Mahjong Companion backup.")
        }

        if replaceExisting {
            storage.deleteAll()
        }

        let ctx = storage.context

        for h in snapshot.hands {
            let e = MHCHandEntity(context: ctx)
            e.id = h.id; e.title = h.title; e.tiles = h.tiles; e.note = h.note
            e.favorite = h.favorite; e.createdAt = h.createdAt; e.updatedAt = h.updatedAt
        }
        for s in snapshot.sessions {
            let e = MHCSessionEntity(context: ctx)
            e.id = s.id; e.date = s.date; e.location = s.location; e.players = s.players
            e.duration = Int32(s.duration); e.score = Int32(s.score); e.note = s.note; e.createdAt = s.createdAt
        }
        for p in snapshot.practices {
            let e = MHCPracticeEntity(context: ctx)
            e.id = p.id; e.type = p.type; e.total = Int32(p.total); e.correct = Int32(p.correct)
            e.wrong = Int32(p.wrong); e.accuracy = p.accuracy; e.streak = Int32(p.streak); e.createdAt = p.createdAt
        }
        for f in snapshot.favorites {
            let e = MHCFavoriteEntity(context: ctx)
            e.id = f.id; e.type = f.type; e.targetID = f.targetID; e.createdAt = f.createdAt
        }

        storage.save()
        return .success(hands: snapshot.hands.count,
                        sessions: snapshot.sessions.count,
                        practices: snapshot.practices.count,
                        favorites: snapshot.favorites.count)
    }
}
