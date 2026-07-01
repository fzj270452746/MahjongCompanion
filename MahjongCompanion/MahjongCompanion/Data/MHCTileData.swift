//
//  MHCTileData.swift
//  MahjongCompanion
//
//  The canonical 34-tile Mahjong set used across the whole app.
//

import Foundation

enum MHCTileData {

    static let allTiles: [MHCTile] = characters + dots + bamboos + winds + dragons

    static func tile(for code: String) -> MHCTile? {
        return lookup[code]
    }

    static func tiles(in suit: MHCTileSuit) -> [MHCTile] {
        return allTiles.filter { $0.suit == suit }
    }

    private static let lookup: [String: MHCTile] = {
        var map: [String: MHCTile] = [:]
        for t in allTiles { map[t.code] = t }
        return map
    }()

    // MARK: Number suits

    private static let characters: [MHCTile] = (1...9).map { v in
        MHCTile(code: "C\(v)",
                suit: .characters,
                value: v,
                name: "\(MHCNumberWord.word(v)) Characters",
                shortLabel: "\(v)萬",
                detail: "The \(MHCNumberWord.word(v).lowercased()) tile in the Characters (Wan) suit.",
                learningNote: "Characters use the 萬 glyph. Count the value number above it to read the tile quickly.")
    }

    private static let dots: [MHCTile] = (1...9).map { v in
        MHCTile(code: "D\(v)",
                suit: .dots,
                value: v,
                name: "\(MHCNumberWord.word(v)) Dots",
                shortLabel: "\(v)筒",
                detail: "The \(MHCNumberWord.word(v).lowercased()) tile in the Dots (Tong) suit, drawn as circles.",
                learningNote: "Dots show \(v) circle\(v == 1 ? "" : "s"). They are also called Circles or Coins.")
    }

    private static let bamboos: [MHCTile] = (1...9).map { v in
        MHCTile(code: "B\(v)",
                suit: .bamboos,
                value: v,
                name: "\(MHCNumberWord.word(v)) Bamboos",
                shortLabel: "\(v)条",
                detail: "The \(MHCNumberWord.word(v).lowercased()) tile in the Bamboos (Tiao) suit.",
                learningNote: "Bamboo 1 is usually drawn as a bird; the rest show \(v) bamboo stick\(v == 1 ? "" : "s").")
    }

    // MARK: Honors

    private static let winds: [MHCTile] = [
        MHCTile(code: "W_E", suit: .winds, value: 0, name: "East Wind", shortLabel: "東",
                detail: "The East wind honor tile. East is the dealer and the prevailing first wind.",
                learningNote: "Winds rotate East, South, West, North. East scores extra as the seat wind."),
        MHCTile(code: "W_S", suit: .winds, value: 0, name: "South Wind", shortLabel: "南",
                detail: "The South wind honor tile.",
                learningNote: "A wind only scores when it matches your seat or the round wind."),
        MHCTile(code: "W_W", suit: .winds, value: 0, name: "West Wind", shortLabel: "西",
                detail: "The West wind honor tile.",
                learningNote: "Honor tiles cannot form runs, only triplets or pairs."),
        MHCTile(code: "W_N", suit: .winds, value: 0, name: "North Wind", shortLabel: "北",
                detail: "The North wind honor tile.",
                learningNote: "There are four of each wind tile in a standard set.")
    ]

    private static let dragons: [MHCTile] = [
        MHCTile(code: "G_R", suit: .dragons, value: 0, name: "Red Dragon", shortLabel: "中",
                detail: "The Red Dragon (Zhong) honor tile.",
                learningNote: "Collecting all three dragons as triplets is the Big Three Dragons pattern."),
        MHCTile(code: "G_G", suit: .dragons, value: 0, name: "Green Dragon", shortLabel: "發",
                detail: "The Green Dragon (Fa) honor tile.",
                learningNote: "Dragons are always honor tiles and form valuable triplets."),
        MHCTile(code: "G_W", suit: .dragons, value: 0, name: "White Dragon", shortLabel: "白",
                detail: "The White Dragon (Bai) honor tile, often drawn as a blank frame.",
                learningNote: "A triplet of any dragon is worth bonus points in most rulesets.")
    ]
}

enum MHCNumberWord {
    static func word(_ v: Int) -> String {
        let words = ["", "One", "Two", "Three", "Four", "Five", "Six", "Seven", "Eight", "Nine"]
        return (v >= 1 && v <= 9) ? words[v] : "\(v)"
    }
}

enum MHCChineseNumeral {
    /// Traditional Chinese numerals used on Characters tiles.
    static func numeral(_ v: Int) -> String {
        let chars = ["", "一", "二", "三", "四", "五", "六", "七", "八", "九"]
        return (v >= 1 && v <= 9) ? chars[v] : "\(v)"
    }
}
