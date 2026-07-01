//
//  MHCSessionLogViewController.swift
//  MahjongCompanion
//
//  Create / edit a game session with a validated input form.
//

import UIKit

final class MHCSessionLogViewController: UIViewController {

    private var editingSession: MHCSessionEntity?

    private let scrollView = UIScrollView()
    private let contentStack = UIStackView()

    private let datePicker = UIDatePicker()
    private let locationField = UITextField()
    private let playersField = UITextField()
    private let durationField = UITextField()
    private let scoreField = UITextField()
    private let noteView = UITextView()

    private let recentList = UIStackView()

    init(editingSession: MHCSessionEntity? = nil) {
        self.editingSession = editingSession
        super.init(nibName: nil, bundle: nil)
    }
    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    override func viewDidLoad() {
        super.viewDidLoad()
        title = editingSession == nil ? "Session Log" : "Edit Session"
        view.backgroundColor = MHCDesign.Color.background
        setupLayout()
        buildForm()
        populateIfEditing()
        reloadRecent()

        let tap = UITapGestureRecognizer(target: view, action: #selector(UIView.endEditing(_:)))
        tap.cancelsTouchesInView = false
        view.addGestureRecognizer(tap)
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        reloadRecent()
    }

    private func setupLayout() {
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.alwaysBounceVertical = true
        scrollView.keyboardDismissMode = .interactive
        view.addSubview(scrollView)

        contentStack.axis = .vertical
        contentStack.spacing = MHCDesign.Spacing.item
        contentStack.translatesAutoresizingMaskIntoConstraints = false
        contentStack.isLayoutMarginsRelativeArrangement = true
        contentStack.layoutMargins = UIEdgeInsets(top: 16, left: 16, bottom: 32, right: 16)
        scrollView.addSubview(contentStack)

        NSLayoutConstraint.activate([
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

    private func buildForm() {
        let card = MHCCardView()
        let formStack = UIStackView()
        formStack.axis = .vertical
        formStack.spacing = 14
        formStack.translatesAutoresizingMaskIntoConstraints = false
        card.addSubview(formStack)
        NSLayoutConstraint.activate([
            formStack.topAnchor.constraint(equalTo: card.topAnchor, constant: 18),
            formStack.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -18),
            formStack.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 18),
            formStack.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -18)
        ])

        datePicker.datePickerMode = .date
        datePicker.maximumDate = Date()
        if #available(iOS 14.0, *) { datePicker.preferredDatePickerStyle = .compact }
        datePicker.setContentHuggingPriority(.required, for: .horizontal)
        formStack.addArrangedSubview(makeFieldRow(title: "Date *", control: datePicker))

        configureField(locationField, placeholder: "e.g. Home Table")
        formStack.addArrangedSubview(makeFieldColumn(title: "Location", field: locationField))

        configureField(playersField, placeholder: "e.g. Alex, Sam, Lee, Me")
        formStack.addArrangedSubview(makeFieldColumn(title: "Players", field: playersField))

        configureField(durationField, placeholder: "Minutes", keyboard: .numberPad)
        formStack.addArrangedSubview(makeFieldColumn(title: "Duration (min)", field: durationField))

        configureField(scoreField, placeholder: "e.g. 32 or -10", keyboard: .numbersAndPunctuation)
        formStack.addArrangedSubview(makeFieldColumn(title: "Score *", field: scoreField))

        noteView.font = MHCDesign.Font.body()
        noteView.textColor = MHCDesign.Color.textPrimary
        noteView.backgroundColor = MHCDesign.Color.surfaceElevated
        noteView.layer.cornerRadius = MHCDesign.Spacing.smallRadius
        noteView.isScrollEnabled = false
        noteView.translatesAutoresizingMaskIntoConstraints = false
        noteView.heightAnchor.constraint(greaterThanOrEqualToConstant: 80).isActive = true
        formStack.addArrangedSubview(makeFieldColumn(title: "Note", customView: noteView))

        contentStack.addArrangedSubview(card)

        // Buttons
        let saveButton = MHCPrimaryButton(title: editingSession == nil ? "Save Session" : "Update Session", style: .filled)
        saveButton.onTap { [weak self] in self?.save() }
        let clearButton = MHCPrimaryButton(title: "Clear", style: .tinted)
        clearButton.onTap { [weak self] in self?.clearForm() }
        let buttonRow = UIStackView(arrangedSubviews: [clearButton, saveButton])
        buttonRow.axis = .horizontal
        buttonRow.distribution = .fillEqually
        buttonRow.spacing = MHCDesign.Spacing.item
        contentStack.addArrangedSubview(buttonRow)

        // Recent sessions section
        let header = MHCSectionHeaderView()
        header.configure(title: "Recent Sessions")
        contentStack.addArrangedSubview(header)

        recentList.axis = .vertical
        recentList.spacing = MHCDesign.Spacing.item
        contentStack.addArrangedSubview(recentList)
    }

    // MARK: Field builders

    private func configureField(_ field: UITextField, placeholder: String, keyboard: UIKeyboardType = .default) {
        field.placeholder = placeholder
        field.font = MHCDesign.Font.body()
        field.textColor = MHCDesign.Color.textPrimary
        field.backgroundColor = MHCDesign.Color.surfaceElevated
        field.layer.cornerRadius = MHCDesign.Spacing.smallRadius
        field.keyboardType = keyboard
        field.clearButtonMode = .whileEditing
        field.translatesAutoresizingMaskIntoConstraints = false
        field.heightAnchor.constraint(equalToConstant: 44).isActive = true
        // Left padding
        let pad = UIView(frame: CGRect(x: 0, y: 0, width: 12, height: 44))
        field.leftView = pad
        field.leftViewMode = .always
    }

    private func makeFieldColumn(title: String, field: UITextField? = nil, customView: UIView? = nil) -> UIView {
        let label = UILabel()
        label.text = title
        label.font = MHCDesign.Font.captionBold()
        label.textColor = MHCDesign.Color.textSecondary
        let content: UIView = field ?? customView ?? UIView()
        let stack = UIStackView(arrangedSubviews: [label, content])
        stack.axis = .vertical
        stack.spacing = 6
        return stack
    }

    private func makeFieldRow(title: String, control: UIView) -> UIView {
        let label = UILabel()
        label.text = title
        label.font = MHCDesign.Font.captionBold()
        label.textColor = MHCDesign.Color.textSecondary
        control.translatesAutoresizingMaskIntoConstraints = false
        let stack = UIStackView(arrangedSubviews: [label, UIView(), control])
        stack.axis = .horizontal
        stack.alignment = .center
        return stack
    }

    // MARK: Populate / validate / save

    private func populateIfEditing() {
        guard let s = editingSession else { return }
        datePicker.date = s.date
        locationField.text = s.location
        playersField.text = s.players
        durationField.text = "\(s.duration)"
        scoreField.text = "\(s.score)"
        noteView.text = s.note
    }

    private func save() {
        view.endEditing(true)

        // Validation: date required (always present), score required + numeric.
        let scoreText = (scoreField.text ?? "").trimmingCharacters(in: .whitespaces)
        guard !scoreText.isEmpty, let score = Int(scoreText) else {
            MHCThemeManager.shared.errorFeedback()
            highlight(scoreField)
            presentAlert(title: "Score Required", message: "Please enter a numeric score (it can be negative).")
            return
        }

        let duration = Int(durationField.text?.trimmingCharacters(in: .whitespaces) ?? "") ?? 0

        if let session = editingSession {
            MHCSessionManager.shared.update(session,
                                            date: datePicker.date,
                                            location: locationField.text ?? "",
                                            players: playersField.text ?? "",
                                            duration: duration,
                                            score: score,
                                            note: noteView.text ?? "")
        } else {
            MHCSessionManager.shared.create(date: datePicker.date,
                                            location: locationField.text ?? "",
                                            players: playersField.text ?? "",
                                            duration: duration,
                                            score: score,
                                            note: noteView.text ?? "")
        }

        MHCThemeManager.shared.successFeedback()
        if editingSession != nil {
            navigationController?.popViewController(animated: true)
        } else {
            clearForm()
            reloadRecent()
            presentAlert(title: "Saved", message: "Your session has been logged.")
        }
    }

    private func clearForm() {
        locationField.text = ""
        playersField.text = ""
        durationField.text = ""
        scoreField.text = ""
        noteView.text = ""
        datePicker.date = Date()
    }

    private func highlight(_ field: UITextField) {
        field.layer.borderWidth = 1.5
        field.layer.borderColor = UIColor.systemRed.cgColor
        let animation = CAKeyframeAnimation(keyPath: "transform.translation.x")
        animation.values = [-8, 8, -6, 6, 0]
        animation.duration = 0.35
        field.layer.add(animation, forKey: "shake")
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.6) {
            field.layer.borderWidth = 0
        }
    }

    private func presentAlert(title: String, message: String) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }

    // MARK: Recent list

    private func reloadRecent() {
        recentList.arrangedSubviews.forEach { $0.removeFromSuperview() }
        let sessions = MHCSessionManager.shared.allSessions()
        if sessions.isEmpty {
            let empty = MHCEmptyStateView()
            empty.configure(icon: "calendar.badge.plus",
                            title: "No sessions yet",
                            message: "Log your first game using the form above.")
            empty.translatesAutoresizingMaskIntoConstraints = false
            empty.heightAnchor.constraint(equalToConstant: 180).isActive = true
            recentList.addArrangedSubview(empty)
            return
        }
        for session in sessions.prefix(8) {
            recentList.addArrangedSubview(makeSessionRow(session))
        }
    }

    private func makeSessionRow(_ session: MHCSessionEntity) -> UIView {
        let card = MHCCardView()
        let title = UILabel()
        title.text = session.location.isEmpty ? "Game Session" : session.location
        title.font = MHCDesign.Font.bodyMedium()
        title.textColor = MHCDesign.Color.textPrimary

        let subtitle = UILabel()
        let dateStr = MHCHistoryManager.dateFormatter.string(from: session.date)
        subtitle.text = "\(dateStr) · Score \(session.score) · \(session.duration) min"
        subtitle.font = MHCDesign.Font.caption()
        subtitle.textColor = MHCDesign.Color.textSecondary
        subtitle.numberOfLines = 0

        let textStack = UIStackView(arrangedSubviews: [title, subtitle])
        textStack.axis = .vertical
        textStack.spacing = 2

        let chevron = UIImageView(image: UIImage(systemName: "chevron.right"))
        chevron.tintColor = MHCDesign.Color.textSecondary
        chevron.setContentHuggingPriority(.required, for: .horizontal)

        let row = UIStackView(arrangedSubviews: [textStack, chevron])
        row.axis = .horizontal
        row.spacing = 12
        row.alignment = .center
        row.isUserInteractionEnabled = false
        row.translatesAutoresizingMaskIntoConstraints = false
        card.addSubview(row)
        NSLayoutConstraint.activate([
            row.topAnchor.constraint(equalTo: card.topAnchor, constant: 14),
            row.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -14),
            row.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 16),
            row.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -16)
        ])

        let tap = MHCTapGesture { [weak self, weak card] in
            card?.playTapAnimation {
                let vc = MHCSessionLogViewController(editingSession: session)
                self?.navigationController?.pushViewController(vc, animated: true)
            }
        }
        card.addGestureRecognizer(tap)

        // Swipe-free delete via long press.
        let longPress = UILongPressGestureRecognizer(target: self, action: nil)
        let lp = MHCLongPressGesture { [weak self] in self?.confirmDelete(session) }
        card.addGestureRecognizer(lp)
        _ = longPress
        return card
    }

    private func confirmDelete(_ session: MHCSessionEntity) {
        let alert = UIAlertController(title: "Delete Session?",
                                      message: "This permanently removes the session log.", preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        alert.addAction(UIAlertAction(title: "Delete", style: .destructive) { [weak self] _ in
            MHCSessionManager.shared.delete(session)
            self?.reloadRecent()
        })
        present(alert, animated: true)
    }
}
