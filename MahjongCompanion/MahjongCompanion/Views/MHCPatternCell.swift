//
//  MHCPatternCell.swift
//  MahjongCompanion
//

import UIKit

final class MHCPatternCell: UICollectionViewCell {

    static let reuseID = "MHCPatternCell"

    private let card = MHCCardView()
    private let nameLabel = UILabel()
    private let difficultyBadge = UILabel()
    private let descLabel = UILabel()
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

        nameLabel.font = MHCDesign.Font.bodyMedium()
        nameLabel.textColor = MHCDesign.Color.textPrimary
        nameLabel.numberOfLines = 1

        difficultyBadge.font = MHCDesign.Font.caption()
        difficultyBadge.textColor = .white
        difficultyBadge.textAlignment = .center
        difficultyBadge.layer.cornerRadius = 8
        difficultyBadge.clipsToBounds = true
        difficultyBadge.translatesAutoresizingMaskIntoConstraints = false

        descLabel.font = MHCDesign.Font.caption()
        descLabel.textColor = MHCDesign.Color.textSecondary
        descLabel.numberOfLines = 2

        favoriteButton.tintColor = MHCDesign.Color.favorite
        favoriteButton.translatesAutoresizingMaskIntoConstraints = false
        favoriteButton.addTarget(self, action: #selector(didTapFavorite), for: .touchUpInside)

        let topRow = UIStackView(arrangedSubviews: [nameLabel, favoriteButton])
        topRow.axis = .horizontal
        topRow.alignment = .center
        favoriteButton.setContentHuggingPriority(.required, for: .horizontal)

        let stack = UIStackView(arrangedSubviews: [topRow, difficultyBadge, descLabel])
        stack.axis = .vertical
        stack.spacing = 6
        stack.alignment = .leading
        stack.translatesAutoresizingMaskIntoConstraints = false
        stack.isUserInteractionEnabled = true
        card.addSubview(stack)

        NSLayoutConstraint.activate([
            card.topAnchor.constraint(equalTo: contentView.topAnchor),
            card.bottomAnchor.constraint(equalTo: contentView.bottomAnchor),
            card.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            card.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),

            stack.topAnchor.constraint(equalTo: card.topAnchor, constant: 14),
            stack.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -14),
            stack.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 16),
            stack.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -16),

            topRow.widthAnchor.constraint(equalTo: stack.widthAnchor),
            favoriteButton.widthAnchor.constraint(equalToConstant: 30),
            favoriteButton.heightAnchor.constraint(equalToConstant: 30),
            difficultyBadge.heightAnchor.constraint(equalToConstant: 20),
            difficultyBadge.widthAnchor.constraint(greaterThanOrEqualToConstant: 76)
        ])
    }

    func configure(pattern: MHCPattern, isFavorite: Bool, favoriteHandler: @escaping () -> Void) {
        nameLabel.text = pattern.name
        descLabel.text = pattern.shortDescription
        difficultyBadge.text = "  \(pattern.difficulty.rawValue)  "
        difficultyBadge.backgroundColor = MHCPatternCell.color(for: pattern.difficulty)
        self.favoriteHandler = favoriteHandler
        favoriteButton.setImage(UIImage(systemName: isFavorite ? "star.fill" : "star"), for: .normal)
    }

    private static func color(for difficulty: MHCPatternDifficulty) -> UIColor {
        switch difficulty {
        case .beginner: return MHCDesign.Color.jade
        case .intermediate: return MHCDesign.Color.primary
        case .advanced: return MHCDesign.Color.accent
        }
    }

    @objc private func didTapFavorite() {
        MHCThemeManager.shared.tapFeedback()
        favoriteHandler?()
    }
}
