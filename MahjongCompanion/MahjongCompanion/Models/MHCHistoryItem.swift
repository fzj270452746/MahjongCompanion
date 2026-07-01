//
//  MHCHistoryItem.swift
//  MahjongCompanion
//
//  Unified view model used by Home recent activity and History aggregation.
//

import Foundation

enum MHCHistoryCategory: String, CaseIterable {
    case hand = "Hand"
    case practice = "Practice"
    case session = "Session"

    var iconName: String {
        switch self {
        case .hand: return "hand.raised"
        case .practice: return "checkmark.seal"
        case .session: return "calendar"
        }
    }
}

struct MHCHistoryItem {
    let id: String
    let category: MHCHistoryCategory
    let title: String
    let subtitle: String
    let date: Date
    var favorite: Bool
}
