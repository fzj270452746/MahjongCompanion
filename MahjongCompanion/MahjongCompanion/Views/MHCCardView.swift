//
//  MHCCardView.swift
//  MahjongCompanion
//
//  Reusable rounded card surface with soft shadow.
//

import UIKit

final class MHCCardView: UIView {

    init() {
        super.init(frame: .zero)
        setup()
    }
    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    private func setup() {
        backgroundColor = MHCDesign.Color.surface
        layer.cornerRadius = MHCDesign.Spacing.cornerRadius
        layer.cornerCurve = .continuous
        layer.shadowColor = UIColor.black.cgColor
        layer.shadowOpacity = 0.10
        layer.shadowRadius = 12
        layer.shadowOffset = CGSize(width: 0, height: 4)
    }

    override func traitCollectionDidChange(_ previous: UITraitCollection?) {
        super.traitCollectionDidChange(previous)
        // Tone down shadow in dark mode.
        layer.shadowOpacity = traitCollection.userInterfaceStyle == .dark ? 0.35 : 0.10
    }

    /// Plays a subtle scale-down/up tap animation. Per spec "Card Scale".
    func playTapAnimation(completion: (() -> Void)? = nil) {
        UIView.animate(withDuration: 0.10, animations: {
            self.transform = CGAffineTransform(scaleX: 0.97, y: 0.97)
        }, completion: { _ in
            UIView.animate(withDuration: 0.12, animations: {
                self.transform = .identity
            }, completion: { _ in completion?() })
        })
    }
}
