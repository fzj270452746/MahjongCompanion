//
//  MHCExportService.swift
//  MahjongCompanion
//
//  Serializes all CoreData records into a portable JSON document.
//

import Foundation

final class MHCExportService {

    static let shared = MHCExportService()
    private init() {}

    private let storage = MHCStorageService.shared

    struct Snapshot: Codable {
        var version: Int
        var exportedAt: Date
        var hands: [HandDTO]
        var sessions: [SessionDTO]
        var practices: [PracticeDTO]
        var favorites: [FavoriteDTO]
    }

    struct HandDTO: Codable {
        var id: String; var title: String; var tiles: String; var note: String
        var favorite: Bool; var createdAt: Date; var updatedAt: Date
    }
    struct SessionDTO: Codable {
        var id: String; var date: Date; var location: String; var players: String
        var duration: Int; var score: Int; var note: String; var createdAt: Date
    }
    struct PracticeDTO: Codable {
        var id: String; var type: String; var total: Int; var correct: Int; var wrong: Int
        var accuracy: Double; var streak: Int; var createdAt: Date
    }
    struct FavoriteDTO: Codable {
        var id: String; var type: String; var targetID: String; var createdAt: Date
    }

    // MARK: Build snapshot

    func makeSnapshot() -> Snapshot {
        let hands: [HandDTO] = MHCHandManager.shared.allHands().map { h in
            HandDTO(id: h.id, title: h.title, tiles: h.tiles, note: h.note,
                    favorite: h.favorite, createdAt: h.createdAt, updatedAt: h.updatedAt)
        }
        let sessions: [SessionDTO] = MHCSessionManager.shared.allSessions().map { s in
            SessionDTO(id: s.id, date: s.date, location: s.location, players: s.players,
                       duration: Int(s.duration), score: Int(s.score), note: s.note, createdAt: s.createdAt)
        }
        let practices: [PracticeDTO] = MHCPracticeManager.shared.allResults().map { p in
            PracticeDTO(id: p.id, type: p.type, total: Int(p.total), correct: Int(p.correct),
                        wrong: Int(p.wrong), accuracy: p.accuracy, streak: Int(p.streak), createdAt: p.createdAt)
        }
        let favEntities = storage.fetch(MHCFavoriteEntity.self, entityName: "MHCFavoriteEntity")
        let favorites: [FavoriteDTO] = favEntities.map { f in
            FavoriteDTO(id: f.id, type: f.type, targetID: f.targetID, createdAt: f.createdAt)
        }
        return Snapshot(version: 1, exportedAt: Date(),
                        hands: hands, sessions: sessions, practices: practices, favorites: favorites)
    }

    func exportData() -> Data? {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        return try? encoder.encode(makeSnapshot())
    }

    /// Writes the snapshot to a temp file and returns its URL for sharing.
    func exportToTemporaryFile() -> URL? {
        guard let data = exportData() else { return nil }
        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent("MahjongCompanion-Backup.json")
        do { try data.write(to: url, options: .atomic); return url }
        catch { return nil }
    }

    /// Human-readable summary for the Settings screen.
    func summaryText() -> String {
        let s = makeSnapshot()
        return "\(s.hands.count) hands · \(s.sessions.count) sessions · \(s.practices.count) practice rounds · \(s.favorites.count) favorites"
    }
}
