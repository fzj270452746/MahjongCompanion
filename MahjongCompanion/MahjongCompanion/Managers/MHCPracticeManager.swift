//
//  MHCPracticeManager.swift
//  MahjongCompanion
//
//  Runs practice sessions and persists their results.
//

import Foundation
import CoreData

final class MHCPracticeManager {

    static let shared = MHCPracticeManager()
    private init() {}

    private let storage = MHCStorageService.shared
    private let entityName = "MHCPracticeEntity"

    let questionsPerRound = 10

    func makeRound(type: MHCPracticeType) -> [MHCPracticeQuestion] {
        return MHCPracticeData.questions(for: type, count: questionsPerRound)
    }

    @discardableResult
    func saveResult(type: MHCPracticeType, total: Int, correct: Int, bestStreak: Int) -> MHCPracticeEntity {
        let p = MHCPracticeEntity(context: storage.context)
        p.id = UUID().uuidString
        p.type = type.rawValue
        p.total = Int32(total)
        p.correct = Int32(correct)
        p.wrong = Int32(max(0, total - correct))
        p.accuracy = total > 0 ? Double(correct) / Double(total) : 0
        p.streak = Int32(bestStreak)
        p.createdAt = Date()
        storage.save()
        return p
    }

    func allResults() -> [MHCPracticeEntity] {
        let sort = [NSSortDescriptor(key: "createdAt", ascending: false)]
        return storage.fetch(MHCPracticeEntity.self, entityName: entityName, sort: sort)
    }

    func result(with id: String) -> MHCPracticeEntity? {
        let predicate = NSPredicate(format: "id == %@", id)
        return storage.fetch(MHCPracticeEntity.self, entityName: entityName, predicate: predicate).first
    }

    func delete(_ p: MHCPracticeEntity) {
        storage.delete(p)
    }

    // MARK: Aggregate statistics

    struct Stats {
        var totalAnswered: Int
        var totalCorrect: Int
        var totalWrong: Int
        var accuracy: Double
        var bestStreak: Int
        var rounds: Int
    }

    func aggregateStats() -> Stats {
        let results = allResults()
        let answered = results.reduce(0) { $0 + Int($1.total) }
        let correct = results.reduce(0) { $0 + Int($1.correct) }
        let wrong = results.reduce(0) { $0 + Int($1.wrong) }
        let best = results.map { Int($0.streak) }.max() ?? 0
        return Stats(totalAnswered: answered,
                     totalCorrect: correct,
                     totalWrong: wrong,
                     accuracy: answered > 0 ? Double(correct) / Double(answered) : 0,
                     bestStreak: best,
                     rounds: results.count)
    }
}
