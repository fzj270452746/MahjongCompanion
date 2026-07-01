//
//  MHCHandBuilderViewController.swift
//  MahjongCompanion
//
//  The core editing tool: add / delete / reorder / save / duplicate / share a hand.
//

import UIKit

final class MHCHandBuilderViewController: UIViewController {

    private let maxTiles = 14

    private var editingHand: MHCHandEntity?
    private var currentCodes: [String] = []

    // Top toolbar
    private let toolbar = UIStackView()
    // Hand area
    private var handCollectionView: UICollectionView!
    private let handEmptyLabel = UILabel()
    private let countLabel = UILabel()
    // Picker
    private let pickerSegment = UISegmentedControl(items: MHCTileSuit.allCases.map { $0.symbol })
    private var pickerCollectionView: UICollectionView!

    private var pickerTiles: [MHCTile] = MHCTileData.tiles(in: .characters)

    init(editingHand: MHCHandEntity? = nil) {
        self.editingHand = editingHand
        if let hand = editingHand {
            self.currentCodes = MHCHandManager.tileCodes(from: hand)
        }
        super.init(nibName: nil, bundle: nil)
    }
    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    override func viewDidLoad() {
        super.viewDidLoad()
        title = editingHand == nil ? "Hand Builder" : "Edit Hand"
        view.backgroundColor = MHCDesign.Color.background
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            image: UIImage(systemName: "ellipsis.circle"), style: .plain,
            target: self, action: #selector(showMoreMenu))
        setupToolbar()
        setupHandArea()
        setupPicker()
        refreshHand()
    }

    // MARK: Toolbar

    private func setupToolbar() {
        let save = makeToolButton(title: "Save", icon: "square.and.arrow.down", action: #selector(saveHand))
        let clear = makeToolButton(title: "Clear", icon: "trash", action: #selector(clearHand))
        let share = makeToolButton(title: "Share", icon: "square.and.arrow.up", action: #selector(shareHand))

        toolbar.axis = .horizontal
        toolbar.distribution = .fillEqually
        toolbar.spacing = MHCDesign.Spacing.item
        toolbar.translatesAutoresizingMaskIntoConstraints = false
        [save, clear, share].forEach { toolbar.addArrangedSubview($0) }
        view.addSubview(toolbar)
        NSLayoutConstraint.activate([
            toolbar.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 12),
            toolbar.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            toolbar.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            toolbar.heightAnchor.constraint(equalToConstant: 46)
        ])
    }

    private func makeToolButton(title: String, icon: String, action: Selector) -> UIView {
        let card = MHCCardView()
        card.translatesAutoresizingMaskIntoConstraints = false

        let iconView = UIImageView(image: UIImage(systemName: icon))
        iconView.tintColor = MHCDesign.Color.primary
        iconView.contentMode = .scaleAspectFit

        let label = UILabel()
        label.text = title
        label.font = MHCDesign.Font.captionBold()
        label.textColor = MHCDesign.Color.textPrimary

        let stack = UIStackView(arrangedSubviews: [iconView, label])
        stack.axis = .horizontal
        stack.spacing = 6
        stack.alignment = .center
        stack.translatesAutoresizingMaskIntoConstraints = false
        stack.isUserInteractionEnabled = false
        card.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.centerXAnchor.constraint(equalTo: card.centerXAnchor),
            stack.centerYAnchor.constraint(equalTo: card.centerYAnchor),
            iconView.widthAnchor.constraint(equalToConstant: 20),
            iconView.heightAnchor.constraint(equalToConstant: 20)
        ])
        let tap = MHCTapGesture { [weak self, weak card] in
            card?.playTapAnimation { self?.perform(action) }
        }
        card.addGestureRecognizer(tap)
        return card
    }

    // MARK: Hand area

    private func setupHandArea() {
        let header = MHCSectionHeaderView()
        header.configure(title: "Your Hand")
        header.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(header)

        countLabel.font = MHCDesign.Font.caption()
        countLabel.textColor = MHCDesign.Color.textSecondary
        countLabel.textAlignment = .right
        countLabel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(countLabel)

        let container = MHCCardView()
        container.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(container)

        let layout = UICollectionViewFlowLayout()
        layout.scrollDirection = .vertical
        layout.itemSize = CGSize(width: 50, height: 70)
        layout.minimumInteritemSpacing = 6
        layout.minimumLineSpacing = 8
        layout.sectionInset = UIEdgeInsets(top: 14, left: 14, bottom: 14, right: 14)

        handCollectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
        handCollectionView.backgroundColor = .clear
        handCollectionView.dataSource = self
        handCollectionView.delegate = self
        handCollectionView.tag = 1
        handCollectionView.register(MHCHandTileCell.self, forCellWithReuseIdentifier: MHCHandTileCell.reuseID)
        handCollectionView.translatesAutoresizingMaskIntoConstraints = false
        container.addSubview(handCollectionView)

        // Drag to reorder.
        let longPress = UILongPressGestureRecognizer(target: self, action: #selector(handleReorder(_:)))
        handCollectionView.addGestureRecognizer(longPress)

        handEmptyLabel.text = "Tap tiles below to build a hand (up to 14).\nLong-press a tile to drag and reorder."
        handEmptyLabel.font = MHCDesign.Font.body()
        handEmptyLabel.textColor = MHCDesign.Color.textSecondary
        handEmptyLabel.textAlignment = .center
        handEmptyLabel.numberOfLines = 0
        handEmptyLabel.translatesAutoresizingMaskIntoConstraints = false
        container.addSubview(handEmptyLabel)

        NSLayoutConstraint.activate([
            header.topAnchor.constraint(equalTo: toolbar.bottomAnchor, constant: 20),
            header.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),

            countLabel.centerYAnchor.constraint(equalTo: header.centerYAnchor),
            countLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            countLabel.leadingAnchor.constraint(greaterThanOrEqualTo: header.trailingAnchor, constant: 8),

            container.topAnchor.constraint(equalTo: header.bottomAnchor, constant: 10),
            container.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            container.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            container.heightAnchor.constraint(equalToConstant: 184),

            handCollectionView.topAnchor.constraint(equalTo: container.topAnchor),
            handCollectionView.bottomAnchor.constraint(equalTo: container.bottomAnchor),
            handCollectionView.leadingAnchor.constraint(equalTo: container.leadingAnchor),
            handCollectionView.trailingAnchor.constraint(equalTo: container.trailingAnchor),

            handEmptyLabel.centerXAnchor.constraint(equalTo: container.centerXAnchor),
            handEmptyLabel.centerYAnchor.constraint(equalTo: container.centerYAnchor),
            handEmptyLabel.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 20),
            handEmptyLabel.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -20)
        ])
        self.handContainer = container
    }
    private var handContainer: UIView?

    // MARK: Picker

    private func setupPicker() {
        let header = MHCSectionHeaderView()
        header.configure(title: "Tile Picker")
        header.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(header)

        pickerSegment.selectedSegmentIndex = 0
        pickerSegment.addTarget(self, action: #selector(pickerSuitChanged), for: .valueChanged)
        pickerSegment.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(pickerSegment)

        let layout = UICollectionViewFlowLayout()
        layout.scrollDirection = .vertical
        layout.itemSize = CGSize(width: 50, height: 70)
        layout.minimumInteritemSpacing = 8
        layout.minimumLineSpacing = 10
        layout.sectionInset = UIEdgeInsets(top: 12, left: 16, bottom: 24, right: 16)

        pickerCollectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
        pickerCollectionView.backgroundColor = .clear
        pickerCollectionView.dataSource = self
        pickerCollectionView.delegate = self
        pickerCollectionView.tag = 2
        pickerCollectionView.register(MHCHandTileCell.self, forCellWithReuseIdentifier: MHCHandTileCell.reuseID)
        pickerCollectionView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(pickerCollectionView)

        NSLayoutConstraint.activate([
            header.topAnchor.constraint(equalTo: (handContainer?.bottomAnchor ?? view.topAnchor), constant: 18),
            header.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),

            pickerSegment.topAnchor.constraint(equalTo: header.bottomAnchor, constant: 10),
            pickerSegment.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            pickerSegment.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),

            pickerCollectionView.topAnchor.constraint(equalTo: pickerSegment.bottomAnchor, constant: 8),
            pickerCollectionView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            pickerCollectionView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            pickerCollectionView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }

    // MARK: Hand mutations

    private func refreshHand() {
        handEmptyLabel.isHidden = !currentCodes.isEmpty
        countLabel.text = "\(currentCodes.count) / \(maxTiles)"
        handCollectionView.reloadData()
    }

    private func addTile(_ code: String) {
        guard currentCodes.count < maxTiles else {
            MHCThemeManager.shared.errorFeedback()
            showToast("Hand is full (max \(maxTiles) tiles)")
            return
        }
        currentCodes.append(code)
        MHCThemeManager.shared.tapFeedback()
        let indexPath = IndexPath(item: currentCodes.count - 1, section: 0)
        handEmptyLabel.isHidden = true
        countLabel.text = "\(currentCodes.count) / \(maxTiles)"
        handCollectionView.performBatchUpdates({
            handCollectionView.insertItems(at: [indexPath])
        }, completion: { _ in
            self.handCollectionView.scrollToItem(at: indexPath, at: .bottom, animated: true)
        })
    }

    private func removeTile(at index: Int) {
        guard index < currentCodes.count else { return }
        currentCodes.remove(at: index)
        MHCThemeManager.shared.tapFeedback()
        handCollectionView.performBatchUpdates({
            handCollectionView.deleteItems(at: [IndexPath(item: index, section: 0)])
        }, completion: { _ in
            self.refreshHand()
        })
    }

    @objc private func pickerSuitChanged() {
        let suit = MHCTileSuit.allCases[pickerSegment.selectedSegmentIndex]
        pickerTiles = MHCTileData.tiles(in: suit)
        pickerCollectionView.reloadData()
    }

    @objc private func handleReorder(_ gesture: UILongPressGestureRecognizer) {
        switch gesture.state {
        case .began:
            guard let indexPath = handCollectionView.indexPathForItem(at: gesture.location(in: handCollectionView)) else { return }
            handCollectionView.beginInteractiveMovementForItem(at: indexPath)
        case .changed:
            handCollectionView.updateInteractiveMovementTargetPosition(gesture.location(in: handCollectionView))
        case .ended:
            handCollectionView.endInteractiveMovement()
        default:
            handCollectionView.cancelInteractiveMovement()
        }
    }

    // MARK: Toolbar actions

    @objc private func saveHand() {
        guard !currentCodes.isEmpty else {
            showToast("Add some tiles before saving")
            return
        }
        let alert = UIAlertController(title: editingHand == nil ? "Save Hand" : "Update Hand",
                                      message: "Name this hand", preferredStyle: .alert)
        alert.addTextField { tf in
            tf.placeholder = "Hand name"
            tf.text = self.editingHand?.title ?? "My Hand"
            tf.clearButtonMode = .whileEditing
        }
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        alert.addAction(UIAlertAction(title: "Save", style: .default) { [weak self] _ in
            guard let self = self else { return }
            let name = alert.textFields?.first?.text?.trimmingCharacters(in: .whitespaces)
            let title = (name?.isEmpty == false) ? name! : "My Hand"
            if let hand = self.editingHand {
                MHCHandManager.shared.update(hand, title: title, tileCodes: self.currentCodes, note: hand.note)
            } else {
                let hand = MHCHandManager.shared.create(title: title, tileCodes: self.currentCodes, note: "")
                self.editingHand = hand
            }
            MHCThemeManager.shared.successFeedback()
            self.showToast("Saved")
            self.title = "Edit Hand"
        })
        present(alert, animated: true)
    }

    @objc private func clearHand() {
        guard !currentCodes.isEmpty else { return }
        let alert = UIAlertController(title: "Clear Hand?",
                                      message: "This removes all tiles from the editor.", preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        alert.addAction(UIAlertAction(title: "Clear", style: .destructive) { [weak self] _ in
            self?.currentCodes.removeAll()
            self?.refreshHand()
        })
        present(alert, animated: true)
    }

    @objc private func shareHand() {
        guard !currentCodes.isEmpty else {
            showToast("Add some tiles before sharing")
            return
        }
        guard let image = renderHandImage() else { return }
        let activity = UIActivityViewController(activityItems: [image], applicationActivities: nil)
        activity.popoverPresentationController?.barButtonItem = navigationItem.rightBarButtonItem
        present(activity, animated: true)
    }

    @objc private func showMoreMenu() {
        let sheet = UIAlertController(title: "Hand Options", message: nil, preferredStyle: .actionSheet)
        sheet.addAction(UIAlertAction(title: "Export PNG", style: .default) { [weak self] _ in self?.exportPNG() })
        if let hand = editingHand {
            sheet.addAction(UIAlertAction(title: "Rename", style: .default) { [weak self] _ in self?.renameHand(hand) })
            sheet.addAction(UIAlertAction(title: "Duplicate", style: .default) { [weak self] _ in
                let copy = MHCHandManager.shared.duplicate(hand)
                self?.editingHand = copy
                self?.currentCodes = MHCHandManager.tileCodes(from: copy)
                self?.refreshHand()
                self?.showToast("Duplicated")
            })
            sheet.addAction(UIAlertAction(title: "Delete", style: .destructive) { [weak self] _ in
                MHCHandManager.shared.delete(hand)
                self?.navigationController?.popViewController(animated: true)
            })
        }
        sheet.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        sheet.popoverPresentationController?.barButtonItem = navigationItem.rightBarButtonItem
        present(sheet, animated: true)
    }

    private func renameHand(_ hand: MHCHandEntity) {
        let alert = UIAlertController(title: "Rename Hand", message: nil, preferredStyle: .alert)
        alert.addTextField { $0.text = hand.title }
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        alert.addAction(UIAlertAction(title: "Save", style: .default) { [weak self] _ in
            let name = alert.textFields?.first?.text?.trimmingCharacters(in: .whitespaces)
            guard let name = name, !name.isEmpty else { return }
            MHCHandManager.shared.rename(hand, to: name)
            self?.showToast("Renamed")
        })
        present(alert, animated: true)
    }

    private func exportPNG() {
        guard let image = renderHandImage(),
              let data = image.pngData() else { return }
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("MahjongHand.png")
        do {
            try data.write(to: url, options: .atomic)
            let activity = UIActivityViewController(activityItems: [url], applicationActivities: nil)
            activity.popoverPresentationController?.barButtonItem = navigationItem.rightBarButtonItem
            present(activity, animated: true)
        } catch {
            showToast("Export failed")
        }
    }

    /// Renders the current hand to an image for sharing/exporting.
    private func renderHandImage() -> UIImage? {
        guard !currentCodes.isEmpty else { return nil }
        let dark = traitCollection.userInterfaceStyle == .dark
        let tileW: CGFloat = 60, tileH: CGFloat = 84, gap: CGFloat = 6, pad: CGFloat = 24
        let perRow = min(currentCodes.count, 7)
        let rows = Int(ceil(Double(currentCodes.count) / 7.0))
        let width = pad * 2 + CGFloat(perRow) * tileW + CGFloat(perRow - 1) * gap
        let height = pad * 2 + CGFloat(rows) * tileH + CGFloat(rows - 1) * gap + 40

        let renderer = UIGraphicsImageRenderer(size: CGSize(width: width, height: height))
        return renderer.image { ctx in
            let bg: UIColor = dark ? UIColor(red: 0.07, green: 0.08, blue: 0.10, alpha: 1) : UIColor(red: 0.95, green: 0.96, blue: 0.98, alpha: 1)
            bg.setFill()
            ctx.fill(CGRect(x: 0, y: 0, width: width, height: height))

            for (index, code) in currentCodes.enumerated() {
                let row = index / 7
                let col = index % 7
                let x = pad + CGFloat(col) * (tileW + gap)
                let y = pad + CGFloat(row) * (tileH + gap)
                let img = MHCTileRenderer.shared.image(for: code, size: CGSize(width: tileW, height: tileH), dark: dark)
                img.draw(in: CGRect(x: x, y: y, width: tileW, height: tileH))
            }

            let title = "Mahjong Companion"
            let attrs: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 16, weight: .semibold),
                .foregroundColor: (dark ? UIColor.white : UIColor.black).withAlphaComponent(0.6)
            ]
            (title as NSString).draw(at: CGPoint(x: pad, y: height - 30), withAttributes: attrs)
        }
    }

    // MARK: Toast

    private func showToast(_ message: String) {
        let toast = UILabel()
        toast.text = message
        toast.font = MHCDesign.Font.captionBold()
        toast.textColor = .white
        toast.backgroundColor = UIColor.black.withAlphaComponent(0.82)
        toast.textAlignment = .center
        toast.alpha = 0
        toast.numberOfLines = 0
        toast.layer.cornerRadius = 12
        toast.clipsToBounds = true
        toast.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(toast)
        NSLayoutConstraint.activate([
            toast.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            toast.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -24),
            toast.leadingAnchor.constraint(greaterThanOrEqualTo: view.leadingAnchor, constant: 40),
            toast.trailingAnchor.constraint(lessThanOrEqualTo: view.trailingAnchor, constant: -40),
            toast.heightAnchor.constraint(greaterThanOrEqualToConstant: 40),
            toast.widthAnchor.constraint(greaterThanOrEqualToConstant: 120)
        ])
        toast.layoutMargins = UIEdgeInsets(top: 8, left: 16, bottom: 8, right: 16)
        UIView.animate(withDuration: 0.2, animations: { toast.alpha = 1 }) { _ in
            UIView.animate(withDuration: 0.3, delay: 1.4, options: []) {
                toast.alpha = 0
            } completion: { _ in toast.removeFromSuperview() }
        }
    }
}

// MARK: - Collection data source / delegate

extension MHCHandBuilderViewController: UICollectionViewDataSource, UICollectionViewDelegate {

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return collectionView.tag == 1 ? currentCodes.count : pickerTiles.count
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: MHCHandTileCell.reuseID, for: indexPath) as! MHCHandTileCell
        if collectionView.tag == 1 {
            cell.configure(code: currentCodes[indexPath.item], showsDelete: true)
        } else {
            cell.configure(code: pickerTiles[indexPath.item].code, showsDelete: false)
        }
        return cell
    }

    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        if collectionView.tag == 1 {
            removeTile(at: indexPath.item)
        } else {
            addTile(pickerTiles[indexPath.item].code)
        }
    }

    func collectionView(_ collectionView: UICollectionView, canMoveItemAt indexPath: IndexPath) -> Bool {
        return collectionView.tag == 1
    }

    func collectionView(_ collectionView: UICollectionView, moveItemAt source: IndexPath, to destination: IndexPath) {
        let moved = currentCodes.remove(at: source.item)
        currentCodes.insert(moved, at: destination.item)
        MHCThemeManager.shared.tapFeedback()
    }
}
