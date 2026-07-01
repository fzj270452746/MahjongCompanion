//
//  MHCPatternDetailSheet.swift
//  MahjongCompanion
//

import UIKit

final class MHCPatternDetailSheet: MHCBottomSheetController {

    private let pattern: MHCPattern
    private var onFavoriteChange: (() -> Void)?
    private var onOpenRelated: ((String) -> Void)?

    init(pattern: MHCPattern,
         onFavoriteChange: (() -> Void)? = nil,
         onOpenRelated: ((String) -> Void)? = nil) {
        self.pattern = pattern
        self.onFavoriteChange = onFavoriteChange
        self.onOpenRelated = onOpenRelated
        super.init()
    }
    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    override func buildContent() {
        addTitle(pattern.name)
        addSubtitle("\(pattern.category.rawValue) · \(pattern.difficulty.rawValue)", color: MHCDesign.Color.primary)

        // Example tiles
        let row = MHCTileRowView(tileHeight: 62)
        row.configure(codes: pattern.exampleTiles)
        row.translatesAutoresizingMaskIntoConstraints = false
        row.heightAnchor.constraint(equalToConstant: 62).isActive = true
        let exampleLabel = UILabel()
        exampleLabel.text = "EXAMPLE TILES"
        exampleLabel.font = MHCDesign.Font.captionBold()
        exampleLabel.textColor = MHCDesign.Color.primary
        contentStack.addArrangedSubview(exampleLabel)
        contentStack.addArrangedSubview(row)

        addParagraph(title: "DESCRIPTION", body: pattern.fullDescription)
        addParagraph(title: "LEARNING TIPS", body: pattern.learningTips)

        // Related patterns
        let related = pattern.relatedPatternIDs.compactMap { MHCPatternData.pattern(for: $0) }
        if !related.isEmpty {
            let relLabel = UILabel()
            relLabel.text = "RELATED PATTERNS"
            relLabel.font = MHCDesign.Font.captionBold()
            relLabel.textColor = MHCDesign.Color.primary
            contentStack.addArrangedSubview(relLabel)
            for r in related {
                let button = MHCPrimaryButton(title: r.name, style: .tinted)
                button.onTap { [weak self] in
                    self?.dismissSheet { self?.onOpenRelated?(r.id) }
                }
                contentStack.addArrangedSubview(button)
            }
        }

        let isFav = MHCFavoriteManager.shared.isFavorite(type: .pattern, targetID: pattern.id)
        let favButton = MHCPrimaryButton(title: isFav ? "Remove from Favorites" : "Add to Favorites",
                                         style: isFav ? .tinted : .filled)
        favButton.onTap { [weak self, weak favButton] in
            guard let self = self else { return }
            let nowFav = MHCFavoriteManager.shared.toggle(type: .pattern, targetID: self.pattern.id)
            favButton?.setTitle(nowFav ? "Remove from Favorites" : "Add to Favorites", for: .normal)
            self.onFavoriteChange?()
        }
        contentStack.addArrangedSubview(favButton)
        addSpacer(4)
    }
}
