//
//  MHCSettingsViewController.swift
//  MahjongCompanion
//
//  Appearance / Language / Haptics / Data / About. Settings persist via UserDefaults.
//

import UIKit
import UniformTypeIdentifiers

final class MHCSettingsViewController: UIViewController {

    private let scrollView = UIScrollView()
    private let contentStack = UIStackView()
    private let theme = MHCThemeManager.shared

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Settings"
        view.backgroundColor = MHCDesign.Color.background
        setupLayout()
        buildSections()
    }

    private func setupLayout() {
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

    private func buildSections() {
        // Appearance
        let appearanceControl = UISegmentedControl(items: MHCThemeManager.Appearance.allCases.map { $0.title })
        appearanceControl.selectedSegmentIndex = theme.appearance.rawValue
        appearanceControl.addTarget(self, action: #selector(appearanceChanged(_:)), for: .valueChanged)
        contentStack.addArrangedSubview(makeSection(title: "Appearance",
                                                    rows: [makeControlRow(title: "Theme", control: appearanceControl, vertical: true)]))

        // Language
        let languageValue = makeValueRow(title: "Language", value: theme.language) { [weak self] in
            self?.showLanguageInfo()
        }
        contentStack.addArrangedSubview(makeSection(title: "Language", rows: [languageValue]))

        // Haptics
        let hapticsSwitch = UISwitch()
        hapticsSwitch.isOn = theme.hapticsEnabled
        hapticsSwitch.onTintColor = MHCDesign.Color.primary
        hapticsSwitch.addTarget(self, action: #selector(hapticsChanged(_:)), for: .valueChanged)
        contentStack.addArrangedSubview(makeSection(title: "Feedback",
                                                    rows: [makeControlRow(title: "Haptics", control: hapticsSwitch, vertical: false)]))

        // Data
        let dataRows = [
            makeActionRow(title: "Export Data", icon: "square.and.arrow.up", color: MHCDesign.Color.primary) { [weak self] in self?.exportData() },
            makeActionRow(title: "Import Data", icon: "square.and.arrow.down", color: MHCDesign.Color.jade) { [weak self] in self?.importData() },
            makeActionRow(title: "Reset All Data", icon: "trash", color: .systemRed) { [weak self] in self?.resetData() }
        ]
        contentStack.addArrangedSubview(makeSection(title: "Data", subtitle: MHCExportService.shared.summaryText(), rows: dataRows))

        // About
        let version = (Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String) ?? "1.0"
        let build = (Bundle.main.infoDictionary?["CFBundleVersion"] as? String) ?? "1"
        let aboutRows = [
            makeValueRow(title: "Version", value: version, action: nil),
            makeValueRow(title: "Build", value: build, action: nil),
            makeValueRow(title: "Copyright", value: "© 2026 Mahjong Companion", action: nil)
        ]
        contentStack.addArrangedSubview(makeSection(title: "About", rows: aboutRows))
    }

    // MARK: Section builders

    private func makeSection(title: String, subtitle: String? = nil, rows: [UIView]) -> UIView {
        let container = UIStackView()
        container.axis = .vertical
        container.spacing = MHCDesign.Spacing.item

        let header = MHCSectionHeaderView()
        header.configure(title: title)
        container.addArrangedSubview(header)

        if let subtitle = subtitle {
            let label = UILabel()
            label.text = subtitle
            label.font = MHCDesign.Font.caption()
            label.textColor = MHCDesign.Color.textSecondary
            label.numberOfLines = 0
            container.addArrangedSubview(label)
        }

        let card = MHCCardView()
        let rowStack = UIStackView()
        rowStack.axis = .vertical
        rowStack.spacing = 0
        rowStack.translatesAutoresizingMaskIntoConstraints = false
        for (i, row) in rows.enumerated() {
            rowStack.addArrangedSubview(row)
            if i < rows.count - 1 {
                let sep = UIView()
                sep.backgroundColor = MHCDesign.Color.separator
                sep.translatesAutoresizingMaskIntoConstraints = false
                sep.heightAnchor.constraint(equalToConstant: 0.5).isActive = true
                rowStack.addArrangedSubview(sep)
            }
        }
        card.addSubview(rowStack)
        NSLayoutConstraint.activate([
            rowStack.topAnchor.constraint(equalTo: card.topAnchor),
            rowStack.bottomAnchor.constraint(equalTo: card.bottomAnchor),
            rowStack.leadingAnchor.constraint(equalTo: card.leadingAnchor),
            rowStack.trailingAnchor.constraint(equalTo: card.trailingAnchor)
        ])
        container.addArrangedSubview(card)
        return container
    }

    private func makeControlRow(title: String, control: UIView, vertical: Bool) -> UIView {
        let label = UILabel()
        label.text = title
        label.font = MHCDesign.Font.body()
        label.textColor = MHCDesign.Color.textPrimary
        control.translatesAutoresizingMaskIntoConstraints = false

        let stack: UIStackView
        if vertical {
            stack = UIStackView(arrangedSubviews: [label, control])
            stack.axis = .vertical
            stack.spacing = 12
            stack.alignment = .fill
        } else {
            stack = UIStackView(arrangedSubviews: [label, UIView(), control])
            stack.axis = .horizontal
            stack.alignment = .center
        }
        return wrapRow(stack)
    }

    private func makeValueRow(title: String, value: String, action: (() -> Void)?) -> UIView {
        let titleLabel = UILabel()
        titleLabel.text = title
        titleLabel.font = MHCDesign.Font.body()
        titleLabel.textColor = MHCDesign.Color.textPrimary

        let valueLabel = UILabel()
        valueLabel.text = value
        valueLabel.font = MHCDesign.Font.body()
        valueLabel.textColor = MHCDesign.Color.textSecondary
        valueLabel.textAlignment = .right

        var views: [UIView] = [titleLabel, UIView(), valueLabel]
        if action != nil {
            let chevron = UIImageView(image: UIImage(systemName: "chevron.right"))
            chevron.tintColor = MHCDesign.Color.textSecondary
            chevron.setContentHuggingPriority(.required, for: .horizontal)
            views.append(chevron)
        }
        let stack = UIStackView(arrangedSubviews: views)
        stack.axis = .horizontal
        stack.spacing = 8
        stack.alignment = .center
        let row = wrapRow(stack)
        if let action = action {
            row.isUserInteractionEnabled = true
            stack.isUserInteractionEnabled = false
            row.addGestureRecognizer(MHCTapGesture {
                MHCThemeManager.shared.tapFeedback()
                action()
            })
        }
        return row
    }

    private func makeActionRow(title: String, icon: String, color: UIColor, action: @escaping () -> Void) -> UIView {
        let iconView = UIImageView(image: UIImage(systemName: icon))
        iconView.tintColor = color
        iconView.contentMode = .scaleAspectFit
        iconView.setContentHuggingPriority(.required, for: .horizontal)
        iconView.translatesAutoresizingMaskIntoConstraints = false
        iconView.widthAnchor.constraint(equalToConstant: 24).isActive = true

        let label = UILabel()
        label.text = title
        label.font = MHCDesign.Font.body()
        label.textColor = color == .systemRed ? .systemRed : MHCDesign.Color.textPrimary

        let chevron = UIImageView(image: UIImage(systemName: "chevron.right"))
        chevron.tintColor = MHCDesign.Color.textSecondary
        chevron.setContentHuggingPriority(.required, for: .horizontal)

        let stack = UIStackView(arrangedSubviews: [iconView, label, UIView(), chevron])
        stack.axis = .horizontal
        stack.spacing = 12
        stack.alignment = .center
        stack.isUserInteractionEnabled = false

        let row = wrapRow(stack)
        row.addGestureRecognizer(MHCTapGesture {
            MHCThemeManager.shared.tapFeedback()
            action()
        })
        return row
    }

    private func wrapRow(_ inner: UIView) -> UIView {
        let row = UIView()
        inner.translatesAutoresizingMaskIntoConstraints = false
        row.addSubview(inner)
        NSLayoutConstraint.activate([
            inner.topAnchor.constraint(equalTo: row.topAnchor, constant: 14),
            inner.bottomAnchor.constraint(equalTo: row.bottomAnchor, constant: -14),
            inner.leadingAnchor.constraint(equalTo: row.leadingAnchor, constant: 16),
            inner.trailingAnchor.constraint(equalTo: row.trailingAnchor, constant: -16)
        ])
        return row
    }

    // MARK: Actions

    @objc private func appearanceChanged(_ sender: UISegmentedControl) {
        guard let appearance = MHCThemeManager.Appearance(rawValue: sender.selectedSegmentIndex) else { return }
        theme.appearance = appearance
        MHCThemeManager.shared.tapFeedback()
    }

    @objc private func hapticsChanged(_ sender: UISwitch) {
        theme.hapticsEnabled = sender.isOn
        if sender.isOn { MHCThemeManager.shared.tapFeedback() }
    }

    private func showLanguageInfo() {
        let alert = UIAlertController(title: "Language",
                                      message: "Mahjong Companion is currently available in English. More languages are coming in future updates.",
                                      preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }

    private func exportData() {
        guard let url = MHCExportService.shared.exportToTemporaryFile() else {
            presentAlert(title: "Export Failed", message: "Could not create the backup file.")
            return
        }
        let activity = UIActivityViewController(activityItems: [url], applicationActivities: nil)
        activity.popoverPresentationController?.sourceView = view
        activity.popoverPresentationController?.sourceRect = CGRect(x: view.bounds.midX, y: view.bounds.midY, width: 0, height: 0)
        present(activity, animated: true)
    }

    private func importData() {
        let picker: UIDocumentPickerViewController
        if #available(iOS 14.0, *) {
            picker = UIDocumentPickerViewController(forOpeningContentTypes: [UTType.json])
        } else {
            picker = UIDocumentPickerViewController(documentTypes: ["public.json"], in: .import)
        }
        picker.delegate = self
        picker.allowsMultipleSelection = false
        present(picker, animated: true)
    }

    private func resetData() {
        let alert = UIAlertController(title: "Reset All Data?",
                                      message: "This permanently deletes all hands, sessions, practice results and favorites. This cannot be undone.",
                                      preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        alert.addAction(UIAlertAction(title: "Reset", style: .destructive) { [weak self] _ in
            MHCStorageService.shared.deleteAll()
            MHCThemeManager.shared.successFeedback()
            self?.refreshDataSummary()
            self?.presentAlert(title: "Done", message: "All data has been reset.")
        })
        present(alert, animated: true)
    }

    private func refreshDataSummary() {
        contentStack.arrangedSubviews.forEach { $0.removeFromSuperview() }
        buildSections()
    }

    private func presentAlert(title: String, message: String) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}

// MARK: - Document picker

extension MHCSettingsViewController: UIDocumentPickerDelegate {

    func documentPicker(_ controller: UIDocumentPickerViewController, didPickDocumentsAt urls: [URL]) {
        guard let url = urls.first else { return }
        let needsStop = url.startAccessingSecurityScopedResource()
        defer { if needsStop { url.stopAccessingSecurityScopedResource() } }

        guard let data = try? Data(contentsOf: url) else {
            presentAlert(title: "Import Failed", message: "Could not read the selected file.")
            return
        }

        let alert = UIAlertController(title: "Import Data",
                                      message: "Replace existing data or merge with it?", preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        alert.addAction(UIAlertAction(title: "Merge", style: .default) { [weak self] _ in self?.performImport(data, replace: false) })
        alert.addAction(UIAlertAction(title: "Replace", style: .destructive) { [weak self] _ in self?.performImport(data, replace: true) })
        present(alert, animated: true)
    }

    private func performImport(_ data: Data, replace: Bool) {
        let result = MHCImportService.shared.importData(data, replaceExisting: replace)
        switch result {
        case .success(let h, let s, let p, let f):
            MHCThemeManager.shared.successFeedback()
            refreshDataSummary()
            presentAlert(title: "Imported",
                         message: "\(h) hands, \(s) sessions, \(p) practice rounds and \(f) favorites imported.")
        case .failure(let message):
            MHCThemeManager.shared.errorFeedback()
            presentAlert(title: "Import Failed", message: message)
        }
    }
}
