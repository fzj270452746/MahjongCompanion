//
//  MHCHistoryViewController.swift
//  MahjongCompanion
//
//  Aggregated history across hands, sessions and practice with search/sort/filter.
//

import UIKit

final class MHCHistoryViewController: UIViewController {

    /// When set on push, scroll to / open the matching item if present.
    var focusItem: MHCHistoryItem?

    private enum SortMode { case newest, oldest, title }

    private let searchBar = UISearchBar()
    private let filterSegment = UISegmentedControl(items: ["All", "Hand", "Practice", "Session"])
    private let sortButton = UIButton(type: .system)
    private var collectionView: UICollectionView!
    private let emptyState = MHCEmptyStateView()

    private let history = MHCHistoryManager.shared
    private var sortMode: SortMode = .newest
    private var items: [MHCHistoryItem] = []

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "History"
        view.backgroundColor = MHCDesign.Color.background
        setupSearch()
        setupControls()
        setupCollection()
        setupEmptyState()
        reload()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        reload()
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        // Present the focused item's detail sheet only after the push transition
        // has finished. Presenting in viewWillAppear (mid-transition) leaves the
        // bottom sheet stuck: the dimming shows but the card never slides up.
        if let focus = focusItem {
            focusItem = nil
            presentDetail(focus)
        }
    }

    private func setupSearch() {
        searchBar.placeholder = "Search history"
        searchBar.delegate = self
        searchBar.searchBarStyle = .minimal
        searchBar.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(searchBar)
        NSLayoutConstraint.activate([
            searchBar.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 4),
            searchBar.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 8),
            searchBar.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -8)
        ])
    }

    private func setupControls() {
        filterSegment.selectedSegmentIndex = 0
        filterSegment.addTarget(self, action: #selector(reload), for: .valueChanged)
        filterSegment.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(filterSegment)

        sortButton.setTitle("Sort: Newest", for: .normal)
        sortButton.titleLabel?.font = MHCDesign.Font.captionBold()
        sortButton.contentHorizontalAlignment = .leading
        sortButton.addTarget(self, action: #selector(changeSort), for: .touchUpInside)
        sortButton.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(sortButton)

        NSLayoutConstraint.activate([
            filterSegment.topAnchor.constraint(equalTo: searchBar.bottomAnchor, constant: 4),
            filterSegment.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            filterSegment.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),

            sortButton.topAnchor.constraint(equalTo: filterSegment.bottomAnchor, constant: 8),
            sortButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 18),
            sortButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16)
        ])
        self.controlsBottom = sortButton
    }
    private var controlsBottom: UIView?

    private func setupCollection() {
        let layout = UICollectionViewCompositionalLayout { _, _ in
            let item = NSCollectionLayoutItem(layoutSize: NSCollectionLayoutSize(
                widthDimension: .fractionalWidth(1.0), heightDimension: .estimated(76)))
            let group = NSCollectionLayoutGroup.horizontal(layoutSize: NSCollectionLayoutSize(
                widthDimension: .fractionalWidth(1.0), heightDimension: .estimated(76)), subitems: [item])
            let section = NSCollectionLayoutSection(group: group)
            section.interGroupSpacing = MHCDesign.Spacing.item
            section.contentInsets = NSDirectionalEdgeInsets(top: 10, leading: 16, bottom: 24, trailing: 16)
            return section
        }
        collectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
        collectionView.backgroundColor = .clear
        collectionView.dataSource = self
        collectionView.delegate = self
        collectionView.keyboardDismissMode = .onDrag
        collectionView.register(MHCHistoryCell.self, forCellWithReuseIdentifier: MHCHistoryCell.reuseID)
        collectionView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(collectionView)
        NSLayoutConstraint.activate([
            collectionView.topAnchor.constraint(equalTo: (controlsBottom?.bottomAnchor ?? view.topAnchor), constant: 6),
            collectionView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            collectionView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            collectionView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }

    private func setupEmptyState() {
        emptyState.translatesAutoresizingMaskIntoConstraints = false
        emptyState.isHidden = true
        view.addSubview(emptyState)
        NSLayoutConstraint.activate([
            emptyState.topAnchor.constraint(equalTo: collectionView.topAnchor),
            emptyState.bottomAnchor.constraint(equalTo: collectionView.bottomAnchor),
            emptyState.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            emptyState.trailingAnchor.constraint(equalTo: view.trailingAnchor)
        ])
    }

    // MARK: Data

    @objc private func reload() {
        var result: [MHCHistoryItem]
        switch filterSegment.selectedSegmentIndex {
        case 1: result = history.items(in: .hand)
        case 2: result = history.items(in: .practice)
        case 3: result = history.items(in: .session)
        default: result = history.allItems()
        }

        let query = (searchBar.text ?? "").trimmingCharacters(in: .whitespaces).lowercased()
        if !query.isEmpty {
            result = result.filter {
                $0.title.lowercased().contains(query) || $0.subtitle.lowercased().contains(query)
            }
        }

        switch sortMode {
        case .newest: result.sort { $0.date > $1.date }
        case .oldest: result.sort { $0.date < $1.date }
        case .title: result.sort { $0.title < $1.title }
        }

        items = result
        let totallyEmpty = history.allItems().isEmpty
        emptyState.configure(
            icon: totallyEmpty ? "tray" : "magnifyingglass",
            title: totallyEmpty ? "No history yet" : "Nothing matches",
            message: totallyEmpty
                ? "Save a hand, log a session or finish a practice round to see it here."
                : "Try a different search or filter.")
        emptyState.isHidden = !items.isEmpty
        collectionView.reloadData()
    }

    @objc private func changeSort() {
        let alert = UIAlertController(title: "Sort History", message: nil, preferredStyle: .actionSheet)
        let modes: [(String, SortMode)] = [("Newest", .newest), ("Oldest", .oldest), ("Title", .title)]
        for (title, mode) in modes {
            alert.addAction(UIAlertAction(title: title, style: .default) { [weak self] _ in
                self?.sortMode = mode
                self?.sortButton.setTitle("Sort: \(title)", for: .normal)
                self?.reload()
            })
        }
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        alert.popoverPresentationController?.sourceView = sortButton
        present(alert, animated: true)
    }

    private func presentDetail(_ item: MHCHistoryItem) {
        let sheet = MHCHistoryDetailSheet(item: item, onOpen: { [weak self] in
            self?.open(item)
        }, onDelete: { [weak self] in
            self?.history.delete(item)
            self?.reload()
        })
        present(sheet, animated: false)
    }

    private func open(_ item: MHCHistoryItem) {
        switch item.category {
        case .hand:
            if let hand = MHCHandManager.shared.hand(with: item.id) {
                navigationController?.pushViewController(MHCHandBuilderViewController(editingHand: hand), animated: true)
            }
        case .session:
            if let s = MHCSessionManager.shared.session(with: item.id) {
                navigationController?.pushViewController(MHCSessionLogViewController(editingSession: s), animated: true)
            }
        case .practice:
            navigationController?.pushViewController(MHCPracticeViewController(), animated: true)
        }
    }
}

extension MHCHistoryViewController: UICollectionViewDataSource, UICollectionViewDelegate {

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return items.count
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: MHCHistoryCell.reuseID, for: indexPath) as! MHCHistoryCell
        cell.configure(item: items[indexPath.item])
        return cell
    }

    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        MHCThemeManager.shared.tapFeedback()
        presentDetail(items[indexPath.item])
    }
}

extension MHCHistoryViewController: UISearchBarDelegate {
    func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) { reload() }
    func searchBarSearchButtonClicked(_ searchBar: UISearchBar) { searchBar.resignFirstResponder() }
}
