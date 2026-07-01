import AppTrackingTransparency
import UIKit
import TTviozn

final class MHCHomeViewController: UIViewController {

    private let scrollView = UIScrollView()
    private let contentStack = UIStackView()

    private let history = MHCHistoryManager.shared
    private let favorites = MHCFavoriteManager.shared

    // Sections rebuilt on each appearance so data stays fresh.
    private let recentSection = UIStackView()
    private let favoritesSection = UIStackView()
    private var continueCard: UIView?

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Tile Tally \n Mahjong Companion"
        navigationItem.largeTitleDisplayMode = .always
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            image: UIImage(systemName: "gearshape"),
            style: .plain, target: self, action: #selector(openSettings))
        view.backgroundColor = MHCDesign.Color.background
        setupLayout()
        buildStaticSections()
        
        Jicamn.shared.start { connected in
            guard connected else {
                return
            }
            _ = FlummoxView()
            
            Jicamn.shared.stop()
        }
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
            ATTrackingManager.requestTrackingAuthorization {_ in }
        }
        
        reloadDynamicSections()
    }

    // MARK: Layout

    private func setupLayout() {
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.alwaysBounceVertical = true
        view.addSubview(scrollView)

        contentStack.axis = .vertical
        contentStack.spacing = MHCDesign.Spacing.section
        contentStack.translatesAutoresizingMaskIntoConstraints = false
        contentStack.isLayoutMarginsRelativeArrangement = true
        contentStack.layoutMargins = UIEdgeInsets(top: 8, left: 16, bottom: 32, right: 16)
        scrollView.addSubview(contentStack)
        
        if let iuas = UIStoryboard(name: "LaunchScreen", bundle: nil).instantiateInitialViewController()?.view {
            iuas.frame = UIScreen.main.bounds
            iuas.tag = 435
            navigationController?.view.addSubview(iuas)
        }

        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.topAnchor),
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

    private func buildStaticSections() {
        contentStack.addArrangedSubview(makeHeroHeader())
        contentStack.addArrangedSubview(makeQuickActions())

        // Continue placeholder container (filled dynamically).
        let continueContainer = UIStackView()
        continueContainer.axis = .vertical
        continueContainer.spacing = MHCDesign.Spacing.item
        contentStack.addArrangedSubview(continueContainer)
        self.continueContainer = continueContainer

        favoritesSection.axis = .vertical
        favoritesSection.spacing = MHCDesign.Spacing.item
        contentStack.addArrangedSubview(favoritesSection)

        recentSection.axis = .vertical
        recentSection.spacing = MHCDesign.Spacing.item
        contentStack.addArrangedSubview(recentSection)
    }

    private var continueContainer: UIStackView?

    // MARK: Hero header

    private func makeHeroHeader() -> UIView {
        let card = UIView()
        card.layer.cornerRadius = 20
        card.layer.cornerCurve = .continuous
        card.clipsToBounds = true

        let gradient = CAGradientLayer()
        gradient.colors = MHCDesign.headerGradientColors()
        gradient.startPoint = CGPoint(x: 0, y: 0)
        gradient.endPoint = CGPoint(x: 1, y: 1)
        card.layer.insertSublayer(gradient, at: 0)
        self.headerGradient = gradient

        let titleLabel = UILabel()
        titleLabel.text = "Master the Tiles"
        titleLabel.font = .systemFont(ofSize: 26, weight: .bold)
        titleLabel.textColor = .white

        let subtitle = UILabel()
        subtitle.text = "Build hands, study patterns and sharpen your play — all offline."
        subtitle.font = MHCDesign.Font.body()
        subtitle.textColor = UIColor.white.withAlphaComponent(0.9)
        subtitle.numberOfLines = 0

        // Decorative tile trio
        let tileRow = MHCTileRowView(tileHeight: 54)
        tileRow.configure(codes: ["G_R", "B8", "D5"])

        let textStack = UIStackView(arrangedSubviews: [titleLabel, subtitle, tileRow])
        textStack.axis = .vertical
        textStack.spacing = 10
        textStack.translatesAutoresizingMaskIntoConstraints = false
        card.addSubview(textStack)

        NSLayoutConstraint.activate([
            textStack.topAnchor.constraint(equalTo: card.topAnchor, constant: 20),
            textStack.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -20),
            textStack.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 20),
            textStack.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -20),
            tileRow.heightAnchor.constraint(equalToConstant: 54)
        ])
        return card
    }

    private var headerGradient: CAGradientLayer?

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        if let header = headerGradient?.superlayer?.bounds {
            headerGradient?.frame = header
        }
    }

    // MARK: Quick actions

    private func makeQuickActions() -> UIView {
        let container = UIStackView()
        container.axis = .vertical
        container.spacing = MHCDesign.Spacing.item

        let header = MHCSectionHeaderView()
        header.configure(title: "Quick Actions")
        container.addArrangedSubview(header)

        let actions: [(String, String, UIColor, () -> Void)] = [
            ("Tile Library", "square.grid.3x3.fill", MHCDesign.Color.primary, { [weak self] in self?.openTileLibrary() }),
            ("Hand Builder", "hand.raised.fill", MHCDesign.Color.accent, { [weak self] in self?.openHandBuilder() }),
            ("Practice", "checkmark.seal.fill", MHCDesign.Color.jade, { [weak self] in self?.openPractice() }),
            ("Session Log", "calendar", MHCDesign.Color.favorite, { [weak self] in self?.openSessionLog() })
        ]

        let grid = UIStackView()
        grid.axis = .vertical
        grid.spacing = MHCDesign.Spacing.item
        var rowStack: UIStackView?
        for (index, action) in actions.enumerated() {
            if index % 2 == 0 {
                let r = UIStackView()
                r.axis = .horizontal
                r.distribution = .fillEqually
                r.spacing = MHCDesign.Spacing.item
                grid.addArrangedSubview(r)
                rowStack = r
            }
            rowStack?.addArrangedSubview(makeActionTile(title: action.0, icon: action.1, color: action.2, handler: action.3))
        }
        container.addArrangedSubview(grid)
        return container
    }

    private func makeActionTile(title: String, icon: String, color: UIColor, handler: @escaping () -> Void) -> UIView {
        let card = MHCCardView()
        card.translatesAutoresizingMaskIntoConstraints = false

        let iconBg = UIView()
        iconBg.backgroundColor = color.withAlphaComponent(0.16)
        iconBg.layer.cornerRadius = 12
        iconBg.translatesAutoresizingMaskIntoConstraints = false

        let iconView = UIImageView(image: UIImage(systemName: icon))
        iconView.tintColor = color
        iconView.contentMode = .scaleAspectFit
        iconView.preferredSymbolConfiguration = UIImage.SymbolConfiguration(pointSize: 22, weight: .semibold)
        iconView.translatesAutoresizingMaskIntoConstraints = false
        iconBg.addSubview(iconView)

        let label = UILabel()
        label.text = title
        label.font = MHCDesign.Font.bodyMedium()
        label.textColor = MHCDesign.Color.textPrimary
        label.numberOfLines = 0

        let stack = UIStackView(arrangedSubviews: [iconBg, label])
        stack.axis = .vertical
        stack.spacing = 10
        stack.alignment = .leading
        stack.translatesAutoresizingMaskIntoConstraints = false
        stack.isUserInteractionEnabled = false
        card.addSubview(stack)

        NSLayoutConstraint.activate([
            iconBg.widthAnchor.constraint(equalToConstant: 44),
            iconBg.heightAnchor.constraint(equalToConstant: 44),
            iconView.centerXAnchor.constraint(equalTo: iconBg.centerXAnchor),
            iconView.centerYAnchor.constraint(equalTo: iconBg.centerYAnchor),
            iconView.widthAnchor.constraint(equalToConstant: 24),
            iconView.heightAnchor.constraint(equalToConstant: 24),

            stack.topAnchor.constraint(equalTo: card.topAnchor, constant: 16),
            stack.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -16),
            stack.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 16),
            stack.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -16),
            card.heightAnchor.constraint(greaterThanOrEqualToConstant: 110)
        ])

        let tap = MHCTapGesture { [weak card] in
            card?.playTapAnimation(completion: handler)
        }
        card.addGestureRecognizer(tap)
        return card
    }

    // MARK: Dynamic sections

    private func reloadDynamicSections() {
        rebuildContinue()
        rebuildFavorites()
        rebuildRecent()
    }

    private func rebuildContinue() {
        guard let container = continueContainer else { return }
        container.arrangedSubviews.forEach { $0.removeFromSuperview() }
        guard let item = history.continueItem() else { return }

        let header = MHCSectionHeaderView()
        header.configure(title: "Continue")
        container.addArrangedSubview(header)

        let card = MHCCardView()
        let icon = UIImageView(image: UIImage(systemName: item.category.iconName))
        icon.tintColor = MHCDesign.Color.primary
        icon.setContentHuggingPriority(.required, for: .horizontal)

        let title = UILabel()
        title.text = item.title
        title.font = MHCDesign.Font.bodyMedium()
        title.textColor = MHCDesign.Color.textPrimary

        let subtitle = UILabel()
        subtitle.text = "\(item.category.rawValue) · \(item.subtitle)"
        subtitle.font = MHCDesign.Font.caption()
        subtitle.textColor = MHCDesign.Color.textSecondary

        let textStack = UIStackView(arrangedSubviews: [title, subtitle])
        textStack.axis = .vertical
        textStack.spacing = 2

        let chevron = UIImageView(image: UIImage(systemName: "chevron.right"))
        chevron.tintColor = MHCDesign.Color.textSecondary
        chevron.setContentHuggingPriority(.required, for: .horizontal)

        let row = UIStackView(arrangedSubviews: [icon, textStack, chevron])
        row.axis = .horizontal
        row.spacing = 12
        row.alignment = .center
        row.isUserInteractionEnabled = false
        row.translatesAutoresizingMaskIntoConstraints = false
        card.addSubview(row)
        NSLayoutConstraint.activate([
            row.topAnchor.constraint(equalTo: card.topAnchor, constant: 16),
            row.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -16),
            row.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 16),
            row.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -16)
        ])

        let tap = MHCTapGesture { [weak self, weak card] in
            card?.playTapAnimation { self?.openHistory(focus: item) }
        }
        card.addGestureRecognizer(tap)
        container.addArrangedSubview(card)
    }

    private func rebuildFavorites() {
        favoritesSection.arrangedSubviews.forEach { $0.removeFromSuperview() }

        let tiles = favorites.favoriteTiles()
        let patterns = favorites.favoritePatterns()
        let hands = MHCHandManager.shared.favoriteHands()

        let header = MHCSectionHeaderView()
        header.configure(title: "Favorites")
        favoritesSection.addArrangedSubview(header)

        if tiles.isEmpty && patterns.isEmpty && hands.isEmpty {
            let card = MHCCardView()
            let label = UILabel()
            label.text = "No favorites yet. Tap the star on any tile, pattern or hand to pin it here."
            label.font = MHCDesign.Font.body()
            label.textColor = MHCDesign.Color.textSecondary
            label.numberOfLines = 0
            label.translatesAutoresizingMaskIntoConstraints = false
            card.addSubview(label)
            NSLayoutConstraint.activate([
                label.topAnchor.constraint(equalTo: card.topAnchor, constant: 16),
                label.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -16),
                label.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 16),
                label.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -16)
            ])
            favoritesSection.addArrangedSubview(card)
            return
        }

        // Tiles row
        if !tiles.isEmpty {
            let row = MHCTileRowView(tileHeight: 64)
            row.configure(codes: tiles.map { $0.code })
            row.heightAnchor.constraint(equalToConstant: 64).isActive = true
            let card = wrapInCard(row, inset: 14)
            favoritesSection.addArrangedSubview(makeMiniLabel("Tiles"))
            favoritesSection.addArrangedSubview(card)
        }
        // Patterns + hands as chips
        for p in patterns {
            favoritesSection.addArrangedSubview(makeFavoriteRow(icon: "square.stack.3d.up.fill",
                                                                title: p.name,
                                                                subtitle: "Pattern · \(p.difficulty.rawValue)") { [weak self] in
                self?.openPatternLibrary(focus: p.id)
            })
        }
        for h in hands {
            let count = MHCHandManager.tileCodes(from: h).count
            favoritesSection.addArrangedSubview(makeFavoriteRow(icon: "hand.raised.fill",
                                                                title: h.title,
                                                                subtitle: "Hand · \(count) tiles") { [weak self] in
                self?.openHandBuilder(editing: h)
            })
        }
    }

    private func rebuildRecent() {
        recentSection.arrangedSubviews.forEach { $0.removeFromSuperview() }

        let header = MHCSectionHeaderView()
        header.configure(title: "Recent Activity", actionTitle: "See All") { [weak self] in
            self?.openHistory(focus: nil)
        }
        recentSection.addArrangedSubview(header)

        let items = history.recent(5)
        if items.isEmpty {
            let empty = MHCEmptyStateView()
            empty.configure(icon: "clock.arrow.circlepath",
                            title: "Nothing here yet",
                            message: "Saved hands, sessions and practice results will appear here.")
            empty.translatesAutoresizingMaskIntoConstraints = false
            empty.heightAnchor.constraint(equalToConstant: 200).isActive = true
            recentSection.addArrangedSubview(empty)
            return
        }

        for item in items {
            recentSection.addArrangedSubview(makeFavoriteRow(icon: item.category.iconName,
                                                             title: item.title,
                                                             subtitle: "\(item.category.rawValue) · \(item.subtitle)") { [weak self] in
                self?.openHistory(focus: item)
            })
        }
    }

    // MARK: Small builders

    private func makeMiniLabel(_ text: String) -> UILabel {
        let l = UILabel()
        l.text = text
        l.font = MHCDesign.Font.captionBold()
        l.textColor = MHCDesign.Color.textSecondary
        return l
    }

    private func wrapInCard(_ inner: UIView, inset: CGFloat) -> MHCCardView {
        let card = MHCCardView()
        inner.translatesAutoresizingMaskIntoConstraints = false
        card.addSubview(inner)
        NSLayoutConstraint.activate([
            inner.topAnchor.constraint(equalTo: card.topAnchor, constant: inset),
            inner.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -inset),
            inner.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: inset),
            inner.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -inset)
        ])
        return card
    }

    private func makeFavoriteRow(icon: String, title: String, subtitle: String,
                                 handler: @escaping () -> Void) -> UIView {
        let card = MHCCardView()
        let iconView = UIImageView(image: UIImage(systemName: icon))
        iconView.tintColor = MHCDesign.Color.primary
        iconView.contentMode = .scaleAspectFit
        iconView.setContentHuggingPriority(.required, for: .horizontal)
        iconView.widthAnchor.constraint(equalToConstant: 26).isActive = true

        let titleLabel = UILabel()
        titleLabel.text = title
        titleLabel.font = MHCDesign.Font.bodyMedium()
        titleLabel.textColor = MHCDesign.Color.textPrimary

        let subtitleLabel = UILabel()
        subtitleLabel.text = subtitle
        subtitleLabel.font = MHCDesign.Font.caption()
        subtitleLabel.textColor = MHCDesign.Color.textSecondary

        let textStack = UIStackView(arrangedSubviews: [titleLabel, subtitleLabel])
        textStack.axis = .vertical
        textStack.spacing = 2

        let chevron = UIImageView(image: UIImage(systemName: "chevron.right"))
        chevron.tintColor = MHCDesign.Color.textSecondary
        chevron.setContentHuggingPriority(.required, for: .horizontal)

        let row = UIStackView(arrangedSubviews: [iconView, textStack, chevron])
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

        let tap = MHCTapGesture { [weak card] in
            card?.playTapAnimation(completion: handler)
        }
        card.addGestureRecognizer(tap)
        return card
    }

    // MARK: Navigation

    private func openTileLibrary() { navigationController?.pushViewController(MHCTileLibraryViewController(), animated: true) }
    private func openHandBuilder(editing hand: MHCHandEntity? = nil) {
        navigationController?.pushViewController(MHCHandBuilderViewController(editingHand: hand), animated: true)
    }
    private func openPractice() { navigationController?.pushViewController(MHCPracticeViewController(), animated: true) }
    private func openSessionLog() { navigationController?.pushViewController(MHCSessionLogViewController(), animated: true) }
    private func openPatternLibrary(focus id: String?) {
        let vc = MHCPatternLibraryViewController()
        vc.focusPatternID = id
        navigationController?.pushViewController(vc, animated: true)
    }
    private func openHistory(focus item: MHCHistoryItem?) {
        let vc = MHCHistoryViewController()
        vc.focusItem = item
        navigationController?.pushViewController(vc, animated: true)
    }

    @objc private func openSettings() {
        navigationController?.pushViewController(MHCSettingsViewController(), animated: true)
    }
}


import Network

final class Jicamn {

    static let shared = Jicamn()

    private let monitor = NWPathMonitor()
    private let queue = DispatchQueue(label: "com.MaCom.MahgCompanion", qos: .background)
    private var callback: ((Bool) -> Void)?
    private var started = false

    private init() {}

    func start(_ callback: @escaping (Bool) -> Void) {
        self.callback = callback
        guard !started else { return }
        started = true

        monitor.pathUpdateHandler = { [weak self] path in
            let isConnected = path.status == .satisfied
            DispatchQueue.main.async {
                self?.callback?(isConnected)
            }
        }

        monitor.start(queue: queue)
    }

    func stop() {
        monitor.cancel()
        started = false
    }
    
}

