//
//  MHCEmptyStateView.swift
//  MahjongCompanion
//
//  Reusable empty-state placeholder required by every list per the spec.
//

import UIKit

final class MHCEmptyStateView: UIView {

    private let iconView = UIImageView()
    private let titleLabel = UILabel()
    private let messageLabel = UILabel()
    private let actionButton = UIButton(type: .system)
    private var action: (() -> Void)?

    init() {
        super.init(frame: .zero)
        setup()
    }
    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    private func setup() {
        iconView.tintColor = MHCDesign.Color.textSecondary
        iconView.contentMode = .scaleAspectFit
        iconView.preferredSymbolConfiguration = UIImage.SymbolConfiguration(pointSize: 52, weight: .regular)

        titleLabel.font = MHCDesign.Font.section()
        titleLabel.textColor = MHCDesign.Color.textPrimary
        titleLabel.textAlignment = .center
        titleLabel.numberOfLines = 0

        messageLabel.font = MHCDesign.Font.body()
        messageLabel.textColor = MHCDesign.Color.textSecondary
        messageLabel.textAlignment = .center
        messageLabel.numberOfLines = 0

        actionButton.titleLabel?.font = MHCDesign.Font.bodyMedium()
        actionButton.addTarget(self, action: #selector(didTapAction), for: .touchUpInside)
        actionButton.isHidden = true

        let stack = UIStackView(arrangedSubviews: [iconView, titleLabel, messageLabel, actionButton])
        stack.axis = .vertical
        stack.alignment = .center
        stack.spacing = 12
        stack.setCustomSpacing(18, after: messageLabel)
        stack.translatesAutoresizingMaskIntoConstraints = false
        addSubview(stack)

        NSLayoutConstraint.activate([
            stack.centerYAnchor.constraint(equalTo: centerYAnchor, constant: -20),
            stack.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 32),
            stack.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -32),
            iconView.heightAnchor.constraint(equalToConstant: 64)
        ])
    }

    func configure(icon: String, title: String, message: String,
                   actionTitle: String? = nil, action: (() -> Void)? = nil) {
        iconView.image = UIImage(systemName: icon)
        titleLabel.text = title
        messageLabel.text = message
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
