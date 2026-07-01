//
//  MHCPracticeQuestion.swift
//  MahjongCompanion
//

import Foundation

enum MHCPracticeType: String, CaseIterable, Codable {
    case tileRecognition = "Tile Recognition"
    case suitRecognition = "Suit Recognition"
    case patternRecognition = "Pattern Recognition"
    case knowledgeQuiz = "Knowledge Quiz"

    var iconName: String {
        switch self {
        case .tileRecognition: return "rectangle.on.rectangle.angled"
        case .suitRecognition: return "square.grid.2x2"
        case .patternRecognition: return "square.stack.3d.up"
        case .knowledgeQuiz: return "questionmark.circle"
        }
    }
}

struct MHCPracticeQuestion {
    let type: MHCPracticeType
    let prompt: String
    let tileCode: String?       // optional tile to render in the question card
    let options: [String]
    let correctIndex: Int
}
