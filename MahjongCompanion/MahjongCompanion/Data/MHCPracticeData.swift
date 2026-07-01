//
//  MHCPracticeData.swift
//  MahjongCompanion
//
//  Generates real practice questions from the tile and pattern datasets.
//

import Foundation

enum MHCPracticeData {

    /// Builds a fresh, shuffled batch of questions for the given type.
    static func questions(for type: MHCPracticeType, count: Int) -> [MHCPracticeQuestion] {
        switch type {
        case .tileRecognition:    return tileQuestions().shuffled().prefix(count).map { $0 }
        case .suitRecognition:    return suitQuestions().shuffled().prefix(count).map { $0 }
        case .patternRecognition: return patternQuestions().shuffled().prefix(count).map { $0 }
        case .knowledgeQuiz:      return knowledgeQuestions().shuffled().prefix(count).map { $0 }
        }
    }

    // MARK: Tile recognition — show a tile, pick its name.

    private static func tileQuestions() -> [MHCPracticeQuestion] {
        let tiles = MHCTileData.allTiles
        return tiles.map { tile in
            var names = tiles.filter { $0.code != tile.code }.map { $0.name }.shuffled().prefix(3).map { $0 }
            names.append(tile.name)
            names.shuffle()
            let correct = names.firstIndex(of: tile.name) ?? 0
            return MHCPracticeQuestion(type: .tileRecognition,
                                       prompt: "Which tile is shown?",
                                       tileCode: tile.code,
                                       options: names,
                                       correctIndex: correct)
        }
    }

    // MARK: Suit recognition — show a tile, pick its suit.

    private static func suitQuestions() -> [MHCPracticeQuestion] {
        let suits = MHCTileSuit.allCases.map { $0.rawValue }
        return MHCTileData.allTiles.map { tile in
            let options = suits.shuffled()
            let correct = options.firstIndex(of: tile.suit.rawValue) ?? 0
            return MHCPracticeQuestion(type: .suitRecognition,
                                       prompt: "Which suit does this tile belong to?",
                                       tileCode: tile.code,
                                       options: options,
                                       correctIndex: correct)
        }
    }

    // MARK: Pattern recognition — describe a pattern, pick its name.

    private static func patternQuestions() -> [MHCPracticeQuestion] {
        let patterns = MHCPatternData.allPatterns
        return patterns.map { pattern in
            var names = patterns.filter { $0.id != pattern.id }.map { $0.name }.shuffled().prefix(3).map { $0 }
            names.append(pattern.name)
            names.shuffle()
            let correct = names.firstIndex(of: pattern.name) ?? 0
            return MHCPracticeQuestion(type: .patternRecognition,
                                       prompt: pattern.shortDescription,
                                       tileCode: pattern.exampleTiles.first,
                                       options: names,
                                       correctIndex: correct)
        }
    }

    // MARK: Knowledge quiz — fixed curated questions.

    private static func knowledgeQuestions() -> [MHCPracticeQuestion] {
        return [
            q("How many tiles are in a standard winning hand?", ["13", "14", "16", "12"], 1),
            q("How many of each tile are in a standard set?", ["2", "3", "4", "5"], 2),
            q("Which tiles can never form a sequence (run)?", ["Honors", "Dots", "Bamboos", "Characters"], 0),
            q("What is a triplet of three identical tiles called?", ["Chow", "Pung", "Kong", "Pair"], 1),
            q("How many wind tiles exist?", ["2", "3", "4", "5"], 2),
            q("Which is NOT a dragon tile?", ["Red", "Green", "White", "Blue"], 3),
            q("A 'Kong' is made of how many identical tiles?", ["2", "3", "4", "5"], 2),
            q("The 'pair' that completes a hand is also called the…", ["Eyes", "Head", "Tail", "Wing"], 0),
            q("In All Sequences, how many runs are needed?", ["2", "3", "4", "5"], 2),
            q("Which suit is drawn as circles?", ["Dots", "Bamboos", "Characters", "Winds"], 0)
        ]
    }

    private static func q(_ prompt: String, _ options: [String], _ correct: Int) -> MHCPracticeQuestion {
        // Shuffle while keeping track of the correct answer text.
        let correctText = options[correct]
        let shuffled = options.shuffled()
        return MHCPracticeQuestion(type: .knowledgeQuiz,
                                   prompt: prompt,
                                   tileCode: nil,
                                   options: shuffled,
                                   correctIndex: shuffled.firstIndex(of: correctText) ?? 0)
    }
}
