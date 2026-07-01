//
//  MHCPatternLibraryViewController.swift
//  MahjongCompanion
//
//  Browse patterns as cards with search, category filter and sort.
//

import UIKit

final class MHCPatternLibraryViewController: UIViewController {

    /// When set, the matching pattern's sheet opens automatically on appear.
    var focusPatternID: String?

    private enum SortMode: Int { case difficulty, name, category }

    private let searchBar = UISearchBar()
    private let categorySegment = UISegmentedControl(items: ["All"] + MHCPatternCategory.allCases.map { $0.rawValue })
    private let sortButton = UIButton(type: .system)
    private var collectionView: UICollectionView!
    private let emptyState = MHCEmptyStateView()

    private let favorites = MHCFavoriteManager.shared
    private var sortMode: SortMode = .difficulty
    private var filtered: [MHCPattern] = MHCPatternData.allPatterns

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Pattern Library"
        view.backgroundColor = MHCDesign.Color.background
        setupSearch()
        setupControls()
        setupCollection()
        setupEmptyState()
        applyFilter()
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        if let id = focusPatternID, let pattern = MHCPatternData.pattern(for: id) {
            focusPatternID = nil
            presentDetail(pattern)
        }
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        collectionView?.reloadData()
    }

    private func setupSearch() {
        searchBar.placeholder = "Search patterns"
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
        categorySegment.selectedSegmentIndex = 0
        categorySegment.addTarget(self, action: #selector(applyFilter), for: .valueChanged)
        categorySegment.translatesAutoresizingMaskIntoConstraints = false

        let scroll = UIScrollView()
        scroll.showsHorizontalScrollIndicator = false
        scroll.translatesAutoresizingMaskIntoConstraints = false
        scroll.addSubview(categorySegment)
        view.addSubview(scroll)

        sortButton.setTitle("Sort: Difficulty", for: .normal)
        sortButton.titleLabel?.font = MHCDesign.Font.captionBold()
        sortButton.contentHorizontalAlignment = .leading
        sortButton.addTarget(self, action: #selector(changeSort), for: .touchUpInside)
        sortButton.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(sortButton)

        NSLayoutConstraint.activate([
            scroll.topAnchor.constraint(equalTo: searchBar.bottomAnchor, constant: 4),
            scroll.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            scroll.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            scroll.heightAnchor.constraint(equalToConstant: 36),

            categorySegment.topAnchor.constraint(equalTo: scroll.topAnchor),
            categorySegment.bottomAnchor.constraint(equalTo: scroll.bottomAnchor),
            categorySegment.leadingAnchor.constraint(equalTo: scroll.leadingAnchor),
            categorySegment.trailingAnchor.constraint(equalTo: scroll.trailingAnchor),
            categorySegment.heightAnchor.constraint(equalTo: scroll.heightAnchor),

            sortButton.topAnchor.constraint(equalTo: scroll.bottomAnchor, constant: 6),
            sortButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 18),
            sortButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16)
        ])
        self.controlsBottom = sortButton
    }
    private var controlsBottom: UIView?

    private func setupCollection() {
        let layout = UICollectionViewCompositionalLayout { _, _ in
            let item = NSCollectionLayoutItem(layoutSize: NSCollectionLayoutSize(
                widthDimension: .fractionalWidth(1.0), heightDimension: .estimated(110)))
            let group = NSCollectionLayoutGroup.horizontal(layoutSize: NSCollectionLayoutSize(
                widthDimension: .fractionalWidth(1.0), heightDimension: .estimated(110)), subitems: [item])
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
        collectionView.register(MHCPatternCell.self, forCellWithReuseIdentifier: MHCPatternCell.reuseID)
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
        emptyState.configure(icon: "magnifyingglass",
                             title: "No patterns found",
                             message: "Try a different search term or category.")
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

    // MARK: Filter + sort

    @objc private func applyFilter() {
        let query = (searchBar.text ?? "").trimmingCharacters(in: .whitespaces).lowercased()
        var result = MHCPatternData.allPatterns

        if categorySegment.selectedSegmentIndex > 0 {
            let category = MHCPatternCategory.allCases[categorySegment.selectedSegmentIndex - 1]
            result = result.filter { $0.category == category }
        }
        if !query.isEmpty {
            result = result.filter {
                $0.name.lowercased().contains(query) || $0.shortDescription.lowercased().contains(query)
            }
        }

        switch sortMode {
        case .difficulty: result.sort { $0.difficulty.sortRank < $1.difficulty.sortRank }
        case .name: result.sort { $0.name < $1.name }
        case .category: result.sort { $0.category.rawValue < $1.category.rawValue }
        }

        filtered = result
        emptyState.isHidden = !filtered.isEmpty
        collectionView.reloadData()
    }

    @objc private func changeSort() {
        let alert = UIAlertController(title: "Sort Patterns", message: nil, preferredStyle: .actionSheet)
        let modes: [(String, SortMode)] = [("Difficulty", .difficulty), ("Name", .name), ("Category", .category)]
        for (title, mode) in modes {
            alert.addAction(UIAlertAction(title: title, style: .default) { [weak self] _ in
                self?.sortMode = mode
                self?.sortButton.setTitle("Sort: \(title)", for: .normal)
                self?.applyFilter()
            })
        }
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        alert.popoverPresentationController?.sourceView = sortButton
        present(alert, animated: true)
    }

    private func presentDetail(_ pattern: MHCPattern) {
        let sheet = MHCPatternDetailSheet(pattern: pattern, onFavoriteChange: { [weak self] in
            self?.collectionView.reloadData()
        }, onOpenRelated: { [weak self] id in
            if let related = MHCPatternData.pattern(for: id) { self?.presentDetail(related) }
        })
        present(sheet, animated: false)
    }
}

extension MHCPatternLibraryViewController: UICollectionViewDataSource, UICollectionViewDelegate {

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return filtered.count
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: MHCPatternCell.reuseID, for: indexPath) as! MHCPatternCell
        let pattern = filtered[indexPath.item]
        let isFav = favorites.isFavorite(type: .pattern, targetID: pattern.id)
        cell.configure(pattern: pattern, isFavorite: isFav) { [weak self] in
            self?.favorites.toggle(type: .pattern, targetID: pattern.id)
            collectionView.reloadItems(at: [indexPath])
        }
        return cell
    }

    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        MHCThemeManager.shared.tapFeedback()
        presentDetail(filtered[indexPath.item])
    }
}

extension MHCPatternLibraryViewController: UISearchBarDelegate {
    func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) { applyFilter() }
    func searchBarSearchButtonClicked(_ searchBar: UISearchBar) { searchBar.resignFirstResponder() }
}
