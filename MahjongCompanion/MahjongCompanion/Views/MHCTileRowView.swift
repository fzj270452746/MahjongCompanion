//
//  MHCTileRowView.swift
//  MahjongCompanion
//
//  Renders a horizontal row of tiles (used by hands and pattern examples).
//

import UIKit

final class MHCTileRowView: UIView {

    private let scrollView = UIScrollView()
    private let stack = UIStackView()
    private let tileHeight: CGFloat

    init(tileHeight: CGFloat = 60) {
        self.tileHeight = tileHeight
        super.init(frame: .zero)
        setup()
    }
    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    private func setup() {
        scrollView.showsHorizontalScrollIndicator = false
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        addSubview(scrollView)

        stack.axis = .horizontal
        stack.spacing = 5
        stack.alignment = .center
        stack.translatesAutoresizingMaskIntoConstraints = false
        scrollView.addSubview(stack)

        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: topAnchor),
            scrollView.bottomAnchor.constraint(equalTo: bottomAnchor),
            scrollView.leadingAnchor.constraint(equalTo: leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: trailingAnchor),

            stack.topAnchor.constraint(equalTo: scrollView.topAnchor),
            stack.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            stack.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            stack.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            stack.heightAnchor.constraint(equalTo: scrollView.heightAnchor)
        ])
    }

    func configure(codes: [String]) {
        stack.arrangedSubviews.forEach { $0.removeFromSuperview() }
        let width = tileHeight * 0.72
        for code in codes {
            let tile = MHCTileView()
            tile.configure(code: code)
            tile.translatesAutoresizingMaskIntoConstraints = false
            tile.widthAnchor.constraint(equalToConstant: width).isActive = true
            tile.heightAnchor.constraint(equalToConstant: tileHeight).isActive = true
            stack.addArrangedSubview(tile)
        }
    }
}
