//
//  MHCSectionHeaderView.swift
//  MahjongCompanion
//
//  Title + optional trailing action label used across dashboard sections.
//

import UIKit

final class MHCSectionHeaderView: UIView {

    private let titleLabel = UILabel()
    private let actionButton = UIButton(type: .system)
    private var action: (() -> Void)?

    init() {
        super.init(frame: .zero)
        setup()
    }
    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    private func setup() {
        titleLabel.font = MHCDesign.Font.section()
        titleLabel.textColor = MHCDesign.Color.textPrimary

        actionButton.titleLabel?.font = MHCDesign.Font.captionBold()
        actionButton.setTitleColor(MHCDesign.Color.primary, for: .normal)
        actionButton.addTarget(self, action: #selector(didTapAction), for: .touchUpInside)
        actionButton.isHidden = true
        actionButton.setContentHuggingPriority(.required, for: .horizontal)

        let stack = UIStackView(arrangedSubviews: [titleLabel, actionButton])
        stack.axis = .horizontal
        stack.alignment = .firstBaseline
        stack.translatesAutoresizingMaskIntoConstraints = false
        addSubview(stack)
        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: topAnchor),
            stack.bottomAnchor.constraint(equalTo: bottomAnchor),
            stack.leadingAnchor.constraint(equalTo: leadingAnchor),
            stack.trailingAnchor.constraint(equalTo: trailingAnchor)
        ])
    }

    func configure(title: String, actionTitle: String? = nil, action: (() -> Void)? = nil) {
        titleLabel.text = title
        self.action = action
        if let actionTitle = actionTitle {
            actionButton.setTitle(actionTitle, for: .normal)
            actionButton.isHidden = false
        } else {
            actionButton.isHidden = true
        }
    }

    @objc private func didTapAction() {
        MHCThemeManager.shared.tapFeedback()
        action?()
    }
}
