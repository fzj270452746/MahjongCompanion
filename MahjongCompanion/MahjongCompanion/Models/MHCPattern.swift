//
//  MHCPattern.swift
//  MahjongCompanion
//

import Foundation

enum MHCPatternDifficulty: String, CaseIterable, Codable {
    case beginner = "Beginner"
    case intermediate = "Intermediate"
    case advanced = "Advanced"

    var sortRank: Int {
        switch self {
        case .beginner: return 0
        case .intermediate: return 1
        case .advanced: return 2
        }
    }
}

enum MHCPatternCategory: String, CaseIterable, Codable {
    case basic = "Basic"
    case suit = "Suit"
    case honor = "Honor"
    case special = "Special"
}

struct MHCPattern: Equatable {
    let id: String
    let name: String
    let category: MHCPatternCategory
    let difficulty: MHCPatternDifficulty
    let shortDescription: String
    let fullDescription: String
    let exampleTiles: [String]    // tile codes
    let learningTips: String
    let relatedPatternIDs: [String]
}
