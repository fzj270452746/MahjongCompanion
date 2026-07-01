//
//  MHCHandTileCell.swift
//  MahjongCompanion
//
//  Tile cell used by Hand Builder for both the hand area and the picker.
//

import UIKit

final class MHCHandTileCell: UICollectionViewCell {

    static let reuseID = "MHCHandTileCell"

    private let tileView = MHCTileView()
    private let deleteBadge = UIImageView()

    override init(frame: CGRect) {
        super.init(frame: frame)
        tileView.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(tileView)

        deleteBadge.image = UIImage(systemName: "minus.circle.fill")
        deleteBadge.tintColor = .systemRed
        deleteBadge.backgroundColor = .clear
        deleteBadge.isHidden = true
        deleteBadge.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(deleteBadge)

        NSLayoutConstraint.activate([
            tileView.topAnchor.constraint(equalTo: contentView.topAnchor),
            tileView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor),
            tileView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            tileView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),

            deleteBadge.topAnchor.constraint(equalTo: contentView.topAnchor, constant: -2),
            deleteBadge.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: 2),
            deleteBadge.widthAnchor.constraint(equalToConstant: 18),
            deleteBadge.heightAnchor.constraint(equalToConstant: 18)
        ])
    }
    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    func configure(code: String, showsDelete: Bool) {
        tileView.configure(code: code)
        deleteBadge.isHidden = !showsDelete
    }

    override var isHighlighted: Bool {
        didSet {
            UIView.animate(withDuration: 0.1) {
                self.transform = self.isHighlighted ? CGAffineTransform(scaleX: 0.92, y: 0.92) : .identity
            }
        }
    }
}
