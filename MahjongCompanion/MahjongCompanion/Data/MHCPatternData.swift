//
//  MHCPatternData.swift
//  MahjongCompanion
//

import Foundation

enum MHCPatternData {

    static func pattern(for id: String) -> MHCPattern? {
        return allPatterns.first { $0.id == id }
    }

    static let allPatterns: [MHCPattern] = [
        MHCPattern(
            id: "P_all_chows",
            name: "All Sequences",
            category: .basic,
            difficulty: .beginner,
            shortDescription: "A hand built entirely from runs of three.",
            fullDescription: "Also called Pinghu. The hand is made of four sequences (three consecutive tiles of the same suit) plus a pair. No triplets are used. It is one of the most common winning shapes for beginners.",
            exampleTiles: ["C2", "C3", "C4", "D5", "D6", "D7", "B7", "B8", "B9"],
            learningTips: "Keep tiles that connect to neighbours. A 4 can grow into 2-3-4 or 4-5-6, so middle tiles are flexible.",
            relatedPatternIDs: ["P_all_triplets", "P_mixed_suit"]
        ),
        MHCPattern(
            id: "P_all_triplets",
            name: "All Triplets",
            category: .basic,
            difficulty: .intermediate,
            shortDescription: "Four triplets and a pair, no runs.",
            fullDescription: "Toitoi. Every set is a triplet (three identical tiles) or a kong, finished with a pair. Because triplets are harder to draw, this pattern scores more than a sequence hand.",
            exampleTiles: ["C3", "C3", "C3", "D7", "D7", "D7", "G_R", "G_R", "G_R"],
            learningTips: "Pair up early and call triplets when you can. Avoid keeping lone middle tiles that only help runs.",
            relatedPatternIDs: ["P_all_chows", "P_three_dragons"]
        ),
        MHCPattern(
            id: "P_mixed_suit",
            name: "Half Flush",
            category: .suit,
            difficulty: .intermediate,
            shortDescription: "One suit plus honor tiles only.",
            fullDescription: "A hand using tiles from a single number suit together with any honor tiles (winds and dragons). It is a stepping stone toward the harder Full Flush.",
            exampleTiles: ["B1", "B2", "B3", "B5", "B5", "W_E", "W_E", "W_E", "G_G"],
            learningTips: "Commit to one suit early and treat honors as triplet material. Discard the off-suit tiles first.",
            relatedPatternIDs: ["P_full_flush", "P_all_chows"]
        ),
        MHCPattern(
            id: "P_full_flush",
            name: "Full Flush",
            category: .suit,
            difficulty: .advanced,
            shortDescription: "Every tile from a single suit.",
            fullDescription: "Qing Yi Se. The entire hand is built from one number suit with no honors at all. A high-value pattern that requires strong tiles and a bit of luck.",
            exampleTiles: ["D1", "D1", "D2", "D3", "D4", "D6", "D7", "D8", "D9"],
            learningTips: "Only pursue a full flush when most of your starting tiles already share a suit. Be ready to fall back to a half flush.",
            relatedPatternIDs: ["P_mixed_suit"]
        ),
        MHCPattern(
            id: "P_seven_pairs",
            name: "Seven Pairs",
            category: .special,
            difficulty: .intermediate,
            shortDescription: "Seven distinct pairs form the hand.",
            fullDescription: "Qi Dui. Instead of sets and a pair, the hand is seven pairs of identical tiles. It bends the normal four-sets-and-a-pair rule and rewards collecting matched tiles.",
            exampleTiles: ["C2", "C2", "D4", "D4", "B6", "B6", "W_S", "W_S", "G_W"],
            learningTips: "Hold any tile that is already paired. Single honor tiles are good pair candidates because opponents discard them.",
            relatedPatternIDs: ["P_all_triplets"]
        ),
        MHCPattern(
            id: "P_three_dragons",
            name: "Big Three Dragons",
            category: .honor,
            difficulty: .advanced,
            shortDescription: "Triplets of all three dragon tiles.",
            fullDescription: "Dai Sangen. The hand contains triplets of the Red, Green and White dragons plus one more set and a pair. One of the highest scoring honor patterns.",
            exampleTiles: ["G_R", "G_R", "G_R", "G_G", "G_G", "G_G", "G_W", "G_W", "G_W"],
            learningTips: "Snap up every dragon you can and call triplets aggressively. The pattern collapses if even one dragon set is missed.",
            relatedPatternIDs: ["P_all_triplets", "P_all_honors"]
        ),
        MHCPattern(
            id: "P_all_honors",
            name: "All Honors",
            category: .honor,
            difficulty: .advanced,
            shortDescription: "Only wind and dragon tiles.",
            fullDescription: "Zi Yi Se. Every tile is a wind or dragon honor. Because honors cannot form runs, the hand is all triplets and a pair made from honors only.",
            exampleTiles: ["W_E", "W_E", "W_E", "W_N", "W_N", "W_N", "G_R", "G_R", "G_R"],
            learningTips: "A very rare pattern. Pursue it only with an unusually honor-heavy opening hand.",
            relatedPatternIDs: ["P_three_dragons"]
        ),
        MHCPattern(
            id: "P_terminals",
            name: "Mixed Terminals",
            category: .special,
            difficulty: .advanced,
            shortDescription: "Every set contains a 1, 9 or honor.",
            fullDescription: "Hun Yao Jiu. Each set and the pair includes a terminal (1 or 9) or an honor tile. Sequences must be 1-2-3 or 7-8-9 only.",
            exampleTiles: ["C1", "C2", "C3", "D7", "D8", "D9", "G_W", "G_W", "W_S"],
            learningTips: "Favour edge tiles and honors. Discard the middle tiles 4, 5 and 6 early.",
            relatedPatternIDs: ["P_all_honors", "P_all_triplets"]
        )
    ]
}
