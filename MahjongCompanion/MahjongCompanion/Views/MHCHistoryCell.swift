//
//  MHCHistoryCell.swift
//  MahjongCompanion
//

import UIKit

final class MHCHistoryCell: UICollectionViewCell {

    static let reuseID = "MHCHistoryCell"

    private let card = MHCCardView()
    private let iconBg = UIView()
    private let iconView = UIImageView()
    private let titleLabel = UILabel()
    private let subtitleLabel = UILabel()
    private let dateLabel = UILabel()
    private let favoriteIcon = UIImageView()

    override init(frame: CGRect) {
        super.init(frame: frame)
        setup()
    }
    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    private func setup() {
        card.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(card)

        iconBg.layer.cornerRadius = 10
        iconBg.translatesAutoresizingMaskIntoConstraints = false
        card.addSubview(iconBg)

        iconView.contentMode = .scaleAspectFit
        iconView.translatesAutoresizingMaskIntoConstraints = false
        iconBg.addSubview(iconView)

        titleLabel.font = MHCDesign.Font.bodyMedium()
        titleLabel.textColor = MHCDesign.Color.textPrimary

        subtitleLabel.font = MHCDesign.Font.caption()
        subtitleLabel.textColor = MHCDesign.Color.textSecondary
        subtitleLabel.numberOfLines = 1

        dateLabel.font = MHCDesign.Font.caption()
        dateLabel.textColor = MHCDesign.Color.textSecondary

        favoriteIcon.image = UIImage(systemName: "star.fill")
        favoriteIcon.tintColor = MHCDesign.Color.favorite
        favoriteIcon.contentMode = .scaleAspectFit
        favoriteIcon.setContentHuggingPriority(.required, for: .horizontal)
        favoriteIcon.translatesAutoresizingMaskIntoConstraints = false

        let textStack = UIStackView(arrangedSubviews: [titleLabel, subtitleLabel, dateLabel])
        textStack.axis = .vertical
        textStack.spacing = 2

        let row = UIStackView(arrangedSubviews: [iconBg, textStack, favoriteIcon])
        row.axis = .horizontal
        row.spacing = 12
        row.alignment = .center
        row.translatesAutoresizingMaskIntoConstraints = false
        card.addSubview(row)

        NSLayoutConstraint.activate([
            card.topAnchor.constraint(equalTo: contentView.topAnchor),
            card.bottomAnchor.constraint(equalTo: contentView.bottomAnchor),
            card.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            card.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),

            iconBg.widthAnchor.constraint(equalToConstant: 42),
            iconBg.heightAnchor.constraint(equalToConstant: 42),
            iconView.centerXAnchor.constraint(equalTo: iconBg.centerXAnchor),
            iconView.centerYAnchor.constraint(equalTo: iconBg.centerYAnchor),
            iconView.widthAnchor.constraint(equalToConstant: 22),
            iconView.heightAnchor.constraint(equalToConstant: 22),
            favoriteIcon.widthAnchor.constraint(equalToConstant: 18),

            row.topAnchor.constraint(equalTo: card.topAnchor, constant: 14),
            row.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -14),
            row.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 14),
            row.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -16)
        ])
    }

    func configure(item: MHCHistoryItem) {
        titleLabel.text = item.title
        subtitleLabel.text = item.subtitle
        dateLabel.text = MHCHistoryManager.dateFormatter.string(from: item.date)
        iconView.image = UIImage(systemName: item.category.iconName)
        let color = MHCHistoryCell.color(for: item.category)
        iconView.tintColor = color
        iconBg.backgroundColor = color.withAlphaComponent(0.16)
        favoriteIcon.isHidden = !item.favorite
    }

    private static func color(for category: MHCHistoryCategory) -> UIColor {
        switch category {
        case .hand: return MHCDesign.Color.accent
        case .practice: return MHCDesign.Color.jade
        case .session: return MHCDesign.Color.primary
        }
    }
}
