//
//  MHCPrimaryButton.swift
//  MahjongCompanion
//
//  Filled pill button used for primary actions, with tap haptics.
//

import UIKit

final class MHCPrimaryButton: UIButton {

    enum Style { case filled, tinted, destructive }

    private var style: Style = .filled
    private var handler: (() -> Void)?

    init(title: String, style: Style = .filled) {
        super.init(frame: .zero)
        self.style = style
        setTitle(title, for: .normal)
        titleLabel?.font = MHCDesign.Font.bodyMedium()
        layer.cornerRadius = 14
        layer.cornerCurve = .continuous
        contentEdgeInsets = UIEdgeInsets(top: 14, left: 22, bottom: 14, right: 22)
        addTarget(self, action: #selector(didTap), for: .touchUpInside)
        addTarget(self, action: #selector(touchDown), for: .touchDown)
        addTarget(self, action: #selector(touchUp), for: [.touchUpInside, .touchUpOutside, .touchCancel])
        applyStyle()
    }
    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    func onTap(_ handler: @escaping () -> Void) { self.handler = handler }

    private func applyStyle() {
        switch style {
        case .filled:
            backgroundColor = MHCDesign.Color.primary
            setTitleColor(.white, for: .normal)
        case .tinted:
            backgroundColor = MHCDesign.Color.primary.withAlphaComponent(0.14)
            setTitleColor(MHCDesign.Color.primary, for: .normal)
        case .destructive:
            backgroundColor = UIColor.systemRed.withAlphaComponent(0.14)
            setTitleColor(.systemRed, for: .normal)
        }
    }

    override func traitCollectionDidChange(_ previous: UITraitCollection?) {
        super.traitCollectionDidChange(previous)
        applyStyle()
    }

    @objc private func didTap() {
        MHCThemeManager.shared.tapFeedback()
        handler?()
    }
    @objc private func touchDown() {
        UIView.animate(withDuration: 0.08) { self.transform = CGAffineTransform(scaleX: 0.97, y: 0.97) }
    }
    @objc private func touchUp() {
        UIView.animate(withDuration: 0.12) { self.transform = .identity }
    }
}
