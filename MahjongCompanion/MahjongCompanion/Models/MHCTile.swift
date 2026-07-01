//
//  MHCTile.swift
//  MahjongCompanion
//
//  Static, value-type models for tiles and patterns (non-CoreData reference data).
//

import Foundation

enum MHCTileSuit: String, CaseIterable, Codable {
    case characters = "Characters"
    case dots = "Dots"
    case bamboos = "Bamboos"
    case winds = "Winds"
    case dragons = "Dragons"

    var symbol: String {
        switch self {
        case .characters: return "万"
        case .dots: return "筒"
        case .bamboos: return "条"
        case .winds: return "风"
        case .dragons: return "中"
        }
    }
}

struct MHCTile: Equatable {
    let code: String          // unique, e.g. "C1", "D5", "W_east", "G_red"
    let suit: MHCTileSuit
    let value: Int            // 1...9 for number suits, 0 for honors
    let name: String          // English name
    let shortLabel: String    // text drawn on the tile face
    let detail: String
    let learningNote: String
}
