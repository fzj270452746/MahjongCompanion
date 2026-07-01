//
//  MHCTileCell.swift
//  MahjongCompanion
//

import UIKit

final class MHCTileCell: UICollectionViewCell {

    static let reuseID = "MHCTileCell"

    private let card = MHCCardView()
    private let tileView = MHCTileView()
    private let nameLabel = UILabel()
    private let favoriteButton = UIButton(type: .system)
    private var favoriteHandler: (() -> Void)?

    override init(frame: CGRect) {
        super.init(frame: frame)
        setup()
    }
    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    private func setup() {
        card.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(card)

        tileView.translatesAutoresizingMaskIntoConstraints = false
        card.addSubview(tileView)

        nameLabel.font = MHCDesign.Font.caption()
        nameLabel.textColor = MHCDesign.Color.textPrimary
        nameLabel.textAlignment = .center
        nameLabel.numberOfLines = 2
        nameLabel.translatesAutoresizingMaskIntoConstraints = false
        card.addSubview(nameLabel)

        favoriteButton.tintColor = MHCDesign.Color.favorite
        favoriteButton.translatesAutoresizingMaskIntoConstraints = false
        favoriteButton.addTarget(self, action: #selector(didTapFavorite), for: .touchUpInside)
        card.addSubview(favoriteButton)

        NSLayoutConstraint.activate([
            card.topAnchor.constraint(equalTo: contentView.topAnchor),
            card.bottomAnchor.constraint(equalTo: contentView.bottomAnchor),
            card.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            card.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),

            tileView.topAnchor.constraint(equalTo: card.topAnchor, constant: 12),
            tileView.centerXAnchor.constraint(equalTo: card.centerXAnchor),
            tileView.widthAnchor.constraint(equalToConstant: 46),
            tileView.heightAnchor.constraint(equalToConstant: 64),

            nameLabel.topAnchor.constraint(equalTo: tileView.bottomAnchor, constant: 8),
            nameLabel.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 4),
            nameLabel.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -4),
            nameLabel.bottomAnchor.constraint(lessThanOrEqualTo: card.bottomAnchor, constant: -8),

            favoriteButton.topAnchor.constraint(equalTo: card.topAnchor, constant: 4),
            favoriteButton.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -4),
            favoriteButton.widthAnchor.constraint(equalToConstant: 30),
            favoriteButton.heightAnchor.constraint(equalToConstant: 30)
        ])
    }

    func configure(tile: MHCTile, isFavorite: Bool, favoriteHandler: @escaping () -> Void) {
        tileView.configure(code: tile.code)
        nameLabel.text = tile.name
        self.favoriteHandler = favoriteHandler
        let icon = isFavorite ? "star.fill" : "star"
        favoriteButton.setImage(UIImage(systemName: icon), for: .normal)
    }

    @objc private func didTapFavorite() {
        MHCThemeManager.shared.tapFeedback()
        favoriteHandler?()
    }
}
