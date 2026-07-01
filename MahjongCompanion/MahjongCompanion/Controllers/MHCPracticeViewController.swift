//
//  MHCPracticeViewController.swift
//  MahjongCompanion
//
//  Quiz flow: pick a type, answer 10 questions, see results, save to CoreData.
//

import UIKit

final class MHCPracticeViewController: UIViewController {

    private enum State { case selectType, answering, finished }

    private let scrollView = UIScrollView()
    private let contentStack = UIStackView()
    private let progressBar = UIProgressView(progressViewStyle: .default)
    private let progressLabel = UILabel()

    private var state: State = .selectType
    private var currentType: MHCPracticeType = .tileRecognition
    private var questions: [MHCPracticeQuestion] = []
    private var index = 0
    private var correctCount = 0
    private var wrongCount = 0
    private var streak = 0
    private var bestStreak = 0
    private var answered = false

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Practice"
        view.backgroundColor = MHCDesign.Color.background
        setupLayout()
        showTypeSelection()
    }

    private func setupLayout() {
        progressBar.progressTintColor = MHCDesign.Color.primary
        progressBar.trackTintColor = MHCDesign.Color.separator
        progressBar.translatesAutoresizingMaskIntoConstraints = false
        progressBar.isHidden = true
        view.addSubview(progressBar)

        progressLabel.font = MHCDesign.Font.caption()
        progressLabel.textColor = MHCDesign.Color.textSecondary
        progressLabel.textAlignment = .center
        progressLabel.translatesAutoresizingMaskIntoConstraints = false
        progressLabel.isHidden = true
        view.addSubview(progressLabel)

        scrollView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.alwaysBounceVertical = true
        view.addSubview(scrollView)

        contentStack.axis = .vertical
        contentStack.spacing = MHCDesign.Spacing.section
        contentStack.translatesAutoresizingMaskIntoConstraints = false
        contentStack.isLayoutMarginsRelativeArrangement = true
        contentStack.layoutMargins = UIEdgeInsets(top: 16, left: 16, bottom: 32, right: 16)
        scrollView.addSubview(contentStack)

        NSLayoutConstraint.activate([
            progressBar.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 8),
            progressBar.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            progressBar.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),

            progressLabel.topAnchor.constraint(equalTo: progressBar.bottomAnchor, constant: 6),
            progressLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),

            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),

            contentStack.topAnchor.constraint(equalTo: scrollView.topAnchor),
            contentStack.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            contentStack.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            contentStack.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            contentStack.widthAnchor.constraint(equalTo: scrollView.widthAnchor)
        ])
    }

    private func clearContent() {
        contentStack.arrangedSubviews.forEach { $0.removeFromSuperview() }
    }

    // MARK: Type selection

    private func showTypeSelection() {
        state = .selectType
        progressBar.isHidden = true
        progressLabel.isHidden = true
        scrollView.contentInset.top = 0
        clearContent()

        let header = UILabel()
        header.text = "Choose a practice mode"
        header.font = MHCDesign.Font.title()
        header.textColor = MHCDesign.Color.textPrimary
        header.numberOfLines = 0
        contentStack.addArrangedSubview(header)

        for type in MHCPracticeType.allCases {
            contentStack.addArrangedSubview(makeTypeCard(type))
        }

        // Lifetime stats
        let stats = MHCPracticeManager.shared.aggregateStats()
        if stats.rounds > 0 {
            contentStack.addArrangedSubview(makeStatsCard(stats))
        }
    }

    private func makeTypeCard(_ type: MHCPracticeType) -> UIView {
        let card = MHCCardView()
        let iconView = UIImageView(image: UIImage(systemName: type.iconName))
        iconView.tintColor = MHCDesign.Color.primary
        iconView.contentMode = .scaleAspectFit
        iconView.setContentHuggingPriority(.required, for: .horizontal)

        let title = UILabel()
        title.text = type.rawValue
        title.font = MHCDesign.Font.bodyMedium()
        title.textColor = MHCDesign.Color.textPrimary

        let subtitle = UILabel()
        subtitle.text = "\(MHCPracticeManager.shared.questionsPerRound) questions"
        subtitle.font = MHCDesign.Font.caption()
        subtitle.textColor = MHCDesign.Color.textSecondary

        let textStack = UIStackView(arrangedSubviews: [title, subtitle])
        textStack.axis = .vertical
        textStack.spacing = 2

        let chevron = UIImageView(image: UIImage(systemName: "chevron.right"))
        chevron.tintColor = MHCDesign.Color.textSecondary
        chevron.setContentHuggingPriority(.required, for: .horizontal)

        let row = UIStackView(arrangedSubviews: [iconView, textStack, chevron])
        row.axis = .horizontal
        row.spacing = 14
        row.alignment = .center
        row.isUserInteractionEnabled = false
        row.translatesAutoresizingMaskIntoConstraints = false
        card.addSubview(row)
        NSLayoutConstraint.activate([
            row.topAnchor.constraint(equalTo: card.topAnchor, constant: 18),
            row.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -18),
            row.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 18),
            row.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -18),
            iconView.widthAnchor.constraint(equalToConstant: 30),
            iconView.heightAnchor.constraint(equalToConstant: 30)
        ])
        let tap = MHCTapGesture { [weak self, weak card] in
            card?.playTapAnimation { self?.startRound(type: type) }
        }
        card.addGestureRecognizer(tap)
        return card
    }

    private func makeStatsCard(_ stats: MHCPracticeManager.Stats) -> UIView {
        let card = MHCCardView()
        let title = UILabel()
        title.text = "Lifetime Stats"
        title.font = MHCDesign.Font.section()
        title.textColor = MHCDesign.Color.textPrimary

        let pct = Int((stats.accuracy * 100).rounded())
        let grid = makeStatGrid([
            ("Rounds", "\(stats.rounds)"),
            ("Answered", "\(stats.totalAnswered)"),
            ("Accuracy", "\(pct)%"),
            ("Best Streak", "\(stats.bestStreak)")
        ])

        let stack = UIStackView(arrangedSubviews: [title, grid])
        stack.axis = .vertical
        stack.spacing = 14
        stack.translatesAutoresizingMaskIntoConstraints = false
        card.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: card.topAnchor, constant: 18),
            stack.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -18),
            stack.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 18),
            stack.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -18)
        ])
        return card
    }

    private func makeStatGrid(_ items: [(String, String)]) -> UIView {
        let grid = UIStackView()
        grid.axis = .vertical
        grid.spacing = 12
        var row: UIStackView?
        for (i, item) in items.enumerated() {
            if i % 2 == 0 {
                let r = UIStackView()
                r.axis = .horizontal
                r.distribution = .fillEqually
                r.spacing = 12
                grid.addArrangedSubview(r)
                row = r
            }
            row?.addArrangedSubview(makeStatTile(title: item.0, value: item.1))
        }
        return grid
    }

    private func makeStatTile(title: String, value: String) -> UIView {
        let container = UIView()
        container.backgroundColor = MHCDesign.Color.surfaceElevated
        container.layer.cornerRadius = MHCDesign.Spacing.smallRadius

        let valueLabel = UILabel()
        valueLabel.text = value
        valueLabel.font = .systemFont(ofSize: 22, weight: .bold)
        valueLabel.textColor = MHCDesign.Color.primary

        let titleLabel = UILabel()
        titleLabel.text = title
        titleLabel.font = MHCDesign.Font.caption()
        titleLabel.textColor = MHCDesign.Color.textSecondary

        let stack = UIStackView(arrangedSubviews: [valueLabel, titleLabel])
        stack.axis = .vertical
        stack.spacing = 2
        stack.alignment = .center
        stack.translatesAutoresizingMaskIntoConstraints = false
        container.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: container.topAnchor, constant: 14),
            stack.bottomAnchor.constraint(equalTo: container.bottomAnchor, constant: -14),
            stack.centerXAnchor.constraint(equalTo: container.centerXAnchor),
            stack.leadingAnchor.constraint(greaterThanOrEqualTo: container.leadingAnchor, constant: 8),
            stack.trailingAnchor.constraint(lessThanOrEqualTo: container.trailingAnchor, constant: -8)
        ])
        return container
    }

    // MARK: Round flow

    private func startRound(type: MHCPracticeType) {
        currentType = type
        questions = MHCPracticeManager.shared.makeRound(type: type)
        index = 0; correctCount = 0; wrongCount = 0; streak = 0; bestStreak = 0
        state = .answering
        progressBar.isHidden = false
        progressLabel.isHidden = false
        scrollView.contentInset.top = 44
        showCurrentQuestion()
    }

    private func showCurrentQuestion() {
        guard index < questions.count else { showResults(); return }
        answered = false
        let question = questions[index]

        progressBar.setProgress(Float(index) / Float(questions.count), animated: true)
        progressLabel.text = "Question \(index + 1) of \(questions.count)"
        clearContent()

        // Question card
        let card = MHCCardView()
        let typeLabel = UILabel()
        typeLabel.text = currentType.rawValue.uppercased()
        typeLabel.font = MHCDesign.Font.captionBold()
        typeLabel.textColor = MHCDesign.Color.primary

        let promptLabel = UILabel()
        promptLabel.text = question.prompt
        promptLabel.font = MHCDesign.Font.title()
        promptLabel.textColor = MHCDesign.Color.textPrimary
        promptLabel.numberOfLines = 0

        let cardStack = UIStackView(arrangedSubviews: [typeLabel, promptLabel])
        cardStack.axis = .vertical
        cardStack.spacing = 10
        cardStack.translatesAutoresizingMaskIntoConstraints = false
        card.addSubview(cardStack)

        var constraints: [NSLayoutConstraint] = [
            cardStack.topAnchor.constraint(equalTo: card.topAnchor, constant: 20),
            cardStack.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 20),
            cardStack.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -20)
        ]

        if let code = question.tileCode {
            let tileView = MHCTileView()
            tileView.configure(code: code)
            tileView.translatesAutoresizingMaskIntoConstraints = false
            card.addSubview(tileView)
            constraints += [
                tileView.topAnchor.constraint(equalTo: cardStack.bottomAnchor, constant: 18),
                tileView.centerXAnchor.constraint(equalTo: card.centerXAnchor),
                tileView.widthAnchor.constraint(equalToConstant: 84),
                tileView.heightAnchor.constraint(equalToConstant: 116),
                tileView.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -20)
            ]
        } else {
            constraints.append(cardStack.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -20))
        }
        NSLayoutConstraint.activate(constraints)
        contentStack.addArrangedSubview(card)

        // Answer buttons
        let answersStack = UIStackView()
        answersStack.axis = .vertical
        answersStack.spacing = MHCDesign.Spacing.item
        for (i, option) in question.options.enumerated() {
            answersStack.addArrangedSubview(makeAnswerButton(text: option, index: i))
        }
        contentStack.addArrangedSubview(answersStack)
    }

    private func makeAnswerButton(text: String, index optionIndex: Int) -> UIButton {
        let button = UIButton(type: .system)
        button.setTitle(text, for: .normal)
        button.titleLabel?.font = MHCDesign.Font.bodyMedium()
        button.titleLabel?.numberOfLines = 0
        button.setTitleColor(MHCDesign.Color.textPrimary, for: .normal)
        button.backgroundColor = MHCDesign.Color.surface
        button.layer.cornerRadius = 14
        button.layer.borderWidth = 1
        button.layer.borderColor = MHCDesign.Color.separator.cgColor
        button.contentEdgeInsets = UIEdgeInsets(top: 16, left: 18, bottom: 16, right: 18)
        button.contentHorizontalAlignment = .leading
        button.tag = optionIndex
        button.addTarget(self, action: #selector(answerTapped(_:)), for: .touchUpInside)
        button.translatesAutoresizingMaskIntoConstraints = false
        button.heightAnchor.constraint(greaterThanOrEqualToConstant: 54).isActive = true
        return button
    }

    @objc private func answerTapped(_ sender: UIButton) {
        guard !answered else { return }
        answered = true
        let question = questions[index]
        let isCorrect = sender.tag == question.correctIndex

        // Reveal correct/wrong styling on all buttons.
        if let answersStack = sender.superview as? UIStackView {
            for case let button as UIButton in answersStack.arrangedSubviews {
                if button.tag == question.correctIndex {
                    button.backgroundColor = MHCDesign.Color.jade.withAlphaComponent(0.2)
                    button.layer.borderColor = MHCDesign.Color.jade.cgColor
                } else if button == sender {
                    button.backgroundColor = UIColor.systemRed.withAlphaComponent(0.18)
                    button.layer.borderColor = UIColor.systemRed.cgColor
                }
                button.isEnabled = false
            }
        }

        if isCorrect {
            correctCount += 1
            streak += 1
            bestStreak = max(bestStreak, streak)
            MHCThemeManager.shared.successFeedback()
            flashCorrect()
        } else {
            wrongCount += 1
            streak = 0
            MHCThemeManager.shared.errorFeedback()
            shakeWrong(sender)
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.9) { [weak self] in
            guard let self = self else { return }
            self.index += 1
            self.showCurrentQuestion()
        }
    }

    // MARK: Animations

    private func flashCorrect() {
        let overlay = UIView()
        overlay.backgroundColor = MHCDesign.Color.jade.withAlphaComponent(0.0)
        overlay.frame = view.bounds
        overlay.isUserInteractionEnabled = false
        view.addSubview(overlay)
        UIView.animate(withDuration: 0.15, animations: {
            overlay.backgroundColor = MHCDesign.Color.jade.withAlphaComponent(0.18)
        }, completion: { _ in
            UIView.animate(withDuration: 0.3, animations: { overlay.alpha = 0 }) { _ in overlay.removeFromSuperview() }
        })
    }

    private func shakeWrong(_ view: UIView) {
        let animation = CAKeyframeAnimation(keyPath: "transform.translation.x")
        animation.values = [-10, 10, -8, 8, -4, 4, 0]
        animation.duration = 0.4
        view.layer.add(animation, forKey: "shake")
    }

    // MARK: Results

    private func showResults() {
        state = .finished
        progressBar.setProgress(1.0, animated: true)
        progressLabel.text = "Complete"

        MHCPracticeManager.shared.saveResult(type: currentType, total: questions.count,
                                             correct: correctCount, bestStreak: bestStreak)
        clearContent()

        let card = MHCCardView()
        let icon = UIImageView(image: UIImage(systemName: "checkmark.seal.fill"))
        icon.tintColor = MHCDesign.Color.jade
        icon.contentMode = .scaleAspectFit
        icon.translatesAutoresizingMaskIntoConstraints = false

        let title = UILabel()
        title.text = "Round Complete!"
        title.font = MHCDesign.Font.title()
        title.textColor = MHCDesign.Color.textPrimary
        title.textAlignment = .center

        let accuracy = questions.isEmpty ? 0 : Int((Double(correctCount) / Double(questions.count) * 100).rounded())
        let grid = makeStatGrid([
            ("Correct", "\(correctCount)"),
            ("Wrong", "\(wrongCount)"),
            ("Accuracy", "\(accuracy)%"),
            ("Best Streak", "\(bestStreak)")
        ])

        let cardStack = UIStackView(arrangedSubviews: [icon, title, grid])
        cardStack.axis = .vertical
        cardStack.spacing = 16
        cardStack.translatesAutoresizingMaskIntoConstraints = false
        card.addSubview(cardStack)
        NSLayoutConstraint.activate([
            icon.heightAnchor.constraint(equalToConstant: 54),
            cardStack.topAnchor.constraint(equalTo: card.topAnchor, constant: 24),
            cardStack.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -24),
            cardStack.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 20),
            cardStack.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -20)
        ])
        contentStack.addArrangedSubview(card)

        let againButton = MHCPrimaryButton(title: "Practice Again", style: .filled)
        againButton.onTap { [weak self] in self?.startRound(type: self?.currentType ?? .tileRecognition) }
        contentStack.addArrangedSubview(againButton)

        let menuButton = MHCPrimaryButton(title: "Back to Modes", style: .tinted)
        menuButton.onTap { [weak self] in self?.showTypeSelection() }
        contentStack.addArrangedSubview(menuButton)
    }
}
