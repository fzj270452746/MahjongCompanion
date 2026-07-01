//
//  MHCTileDetailSheet.swift
//  MahjongCompanion
//
//  Bottom sheet describing a single tile, with a favorite toggle.
//

import UIKit

final class MHCTileDetailSheet: MHCBottomSheetController {

    private let tile: MHCTile
    private var onFavoriteChange: (() -> Void)?

    init(tile: MHCTile, onFavoriteChange: (() -> Void)? = nil) {
        self.tile = tile
        self.onFavoriteChange = onFavoriteChange
        super.init()
    }
    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    override func buildContent() {
        // Big tile preview
        let tileView = MHCTileView()
        tileView.configure(code: tile.code)
        tileView.translatesAutoresizingMaskIntoConstraints = false
        let holder = UIView()
        holder.addSubview(tileView)
        NSLayoutConstraint.activate([
            tileView.topAnchor.constraint(equalTo: holder.topAnchor),
            tileView.bottomAnchor.constraint(equalTo: holder.bottomAnchor),
            tileView.centerXAnchor.constraint(equalTo: holder.centerXAnchor),
            tileView.widthAnchor.constraint(equalToConstant: 92),
            tileView.heightAnchor.constraint(equalToConstant: 128),
            holder.heightAnchor.constraint(equalToConstant: 128)
        ])
        contentStack.addArrangedSubview(holder)

        addTitle(tile.name)
        addSubtitle(tile.suit.rawValue, color: MHCDesign.Color.primary)
        addParagraph(title: "DESCRIPTION", body: tile.detail)
        addParagraph(title: "LEARNING NOTE", body: tile.learningNote)

        let isFav = MHCFavoriteManager.shared.isFavorite(type: .tile, targetID: tile.code)
        let button = MHCPrimaryButton(title: isFav ? "Remove from Favorites" : "Add to Favorites",
                                      style: isFav ? .tinted : .filled)
        button.onTap { [weak self, weak button] in
            guard let self = self else { return }
            let nowFav = MHCFavoriteManager.shared.toggle(type: .tile, targetID: self.tile.code)
            button?.setTitle(nowFav ? "Remove from Favorites" : "Add to Favorites", for: .normal)
            self.onFavoriteChange?()
        }
        contentStack.addArrangedSubview(button)
        addSpacer(4)
    }
}
