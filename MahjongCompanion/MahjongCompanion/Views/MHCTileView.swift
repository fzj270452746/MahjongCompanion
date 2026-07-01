//
//  MHCTileView.swift
//  MahjongCompanion
//
//  Displays a single rendered tile. Re-renders on size/appearance change.
//

import UIKit

final class MHCTileView: UIView {

    private let imageView = UIImageView()
    private(set) var code: String = ""

    init() {
        super.init(frame: .zero)
        imageView.contentMode = .scaleAspectFit
        imageView.translatesAutoresizingMaskIntoConstraints = false
        addSubview(imageView)
        NSLayoutConstraint.activate([
            imageView.topAnchor.constraint(equalTo: topAnchor),
            imageView.bottomAnchor.constraint(equalTo: bottomAnchor),
            imageView.leadingAnchor.constraint(equalTo: leadingAnchor),
            imageView.trailingAnchor.constraint(equalTo: trailingAnchor)
        ])
    }
    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    func configure(code: String) {
        self.code = code
        setNeedsLayout()
        layoutIfNeeded()
        renderIfNeeded()
    }

    private var lastRenderedKey: String = ""

    private func renderIfNeeded() {
        guard !code.isEmpty, bounds.width > 1, bounds.height > 1 else { return }
        let dark = traitCollection.userInterfaceStyle == .dark
        let key = "\(code)_\(Int(bounds.width))x\(Int(bounds.height))_\(dark ? 1 : 0)"
        guard key != lastRenderedKey else { return }
        lastRenderedKey = key
        imageView.image = MHCTileRenderer.shared.image(for: code, size: bounds.size, dark: dark)
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        renderIfNeeded()
    }

    override func traitCollectionDidChange(_ previous: UITraitCollection?) {
        super.traitCollectionDidChange(previous)
        if traitCollection.userInterfaceStyle != previous?.userInterfaceStyle {
            renderIfNeeded()
        }
    }
}
