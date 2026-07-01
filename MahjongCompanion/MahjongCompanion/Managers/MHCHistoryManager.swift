//
//  MHCHistoryManager.swift
//  MahjongCompanion
//
//  Aggregates hands, sessions and practice results into a unified history feed.
//

import Foundation

final class MHCHistoryManager {

    static let shared = MHCHistoryManager()
    private init() {}

    static let dateFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateStyle = .medium
        f.timeStyle = .none
        return f
    }()

    static let dateTimeFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateStyle = .medium
        f.timeStyle = .short
        return f
    }()

    /// All records merged and sorted newest first.
    func allItems() -> [MHCHistoryItem] {
        var items: [MHCHistoryItem] = []
        items.append(contentsOf: handItems())
        items.append(contentsOf: sessionItems())
        items.append(contentsOf: practiceItems())
        return items.sorted { $0.date > $1.date }
    }

    func items(in category: MHCHistoryCategory) -> [MHCHistoryItem] {
        switch category {
        case .hand: return handItems()
        case .session: return sessionItems()
        case .practice: return practiceItems()
        }
    }

    func recent(_ count: Int) -> [MHCHistoryItem] {
        return Array(allItems().prefix(count))
    }

    func continueItem() -> MHCHistoryItem? {
        return allItems().first
    }

    // MARK: Category builders

    private func handItems() -> [MHCHistoryItem] {
        return MHCHandManager.shared.allHands().map { hand in
            let tileCount = MHCHandManager.tileCodes(from: hand).count
            return MHCHistoryItem(id: hand.id,
                                  category: .hand,
                                  title: hand.title,
                                  subtitle: "\(tileCount) tiles",
                                  date: hand.updatedAt,
                                  favorite: hand.favorite)
        }
    }

    private func sessionItems() -> [MHCHistoryItem] {
        return MHCSessionManager.shared.allSessions().map { s in
            MHCHistoryItem(id: s.id,
                           category: .session,
                           title: s.location.isEmpty ? "Game Session" : s.location,
                           subtitle: "Score \(s.score) · \(s.duration) min",
                           date: s.date,
                           favorite: false)
        }
    }

    private func practiceItems() -> [MHCHistoryItem] {
        return MHCPracticeManager.shared.allResults().map { p in
            let pct = Int((p.accuracy * 100).rounded())
            return MHCHistoryItem(id: p.id,
                                  category: .practice,
                                  title: p.type,
                                  subtitle: "\(p.correct)/\(p.total) · \(pct)% accuracy",
                                  date: p.createdAt,
                                  favorite: false)
        }
    }

    // MARK: Deletion routed back to the owning manager

    func delete(_ item: MHCHistoryItem) {
        switch item.category {
        case .hand:
            if let h = MHCHandManager.shared.hand(with: item.id) { MHCHandManager.shared.delete(h) }
        case .session:
            if let s = MHCSessionManager.shared.session(with: item.id) { MHCSessionManager.shared.delete(s) }
        case .practice:
            if let p = MHCPracticeManager.shared.result(with: item.id) { MHCPracticeManager.shared.delete(p) }
        }
    }
}
