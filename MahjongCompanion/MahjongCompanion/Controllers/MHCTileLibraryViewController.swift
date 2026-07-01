//
//  MHCTileLibraryViewController.swift
//  MahjongCompanion
//
//  Browse all 34 tiles in a 3-column grid with search + category filter.
//

import UIKit

final class MHCTileLibraryViewController: UIViewController {

    private let searchBar = UISearchBar()
    private let segmented = UISegmentedControl(items: ["All"] + MHCTileSuit.allCases.map { $0.rawValue })
    private var collectionView: UICollectionView!
    private let emptyState = MHCEmptyStateView()

    private let favorites = MHCFavoriteManager.shared
    private var allItems: [MHCTile] = MHCTileData.allTiles
    private var filtered: [MHCTile] = MHCTileData.allTiles

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Tile Library"
        view.backgroundColor = MHCDesign.Color.background
        setupSearch()
        setupSegment()
        setupCollection()
        setupEmptyState()
        applyFilter()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        collectionView.reloadData()
    }

    // MARK: Setup

    private func setupSearch() {
        searchBar.placeholder = "Search tiles"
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

    private func setupSegment() {
        segmented.selectedSegmentIndex = 0
        segmented.addTarget(self, action: #selector(applyFilter), for: .valueChanged)
        segmented.translatesAutoresizingMaskIntoConstraints = false
        let scroll = UIScrollView()
        scroll.showsHorizontalScrollIndicator = false
        scroll.translatesAutoresizingMaskIntoConstraints = false
        scroll.addSubview(segmented)
        view.addSubview(scroll)
        NSLayoutConstraint.activate([
            scroll.topAnchor.constraint(equalTo: searchBar.bottomAnchor, constant: 4),
            scroll.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            scroll.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            scroll.heightAnchor.constraint(equalToConstant: 36),

            segmented.topAnchor.constraint(equalTo: scroll.topAnchor),
            segmented.bottomAnchor.constraint(equalTo: scroll.bottomAnchor),
            segmented.leadingAnchor.constraint(equalTo: scroll.leadingAnchor),
            segmented.trailingAnchor.constraint(equalTo: scroll.trailingAnchor),
            segmented.heightAnchor.constraint(equalTo: scroll.heightAnchor)
        ])
        self.segmentScroll = scroll
    }
    private var segmentScroll: UIScrollView?

    private func setupCollection() {
        let layout = UICollectionViewCompositionalLayout { _, _ in
            let item = NSCollectionLayoutItem(layoutSize: NSCollectionLayoutSize(
                widthDimension: .fractionalWidth(1.0 / 3.0),
                heightDimension: .fractionalHeight(1.0)))
            item.contentInsets = NSDirectionalEdgeInsets(top: 6, leading: 6, bottom: 6, trailing: 6)
            let group = NSCollectionLayoutGroup.horizontal(layoutSize: NSCollectionLayoutSize(
                widthDimension: .fractionalWidth(1.0),
                heightDimension: .absolute(130)), subitems: [item])
            let section = NSCollectionLayoutSection(group: group)
            section.contentInsets = NSDirectionalEdgeInsets(top: 8, leading: 10, bottom: 24, trailing: 10)
            return section
        }
        collectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
        collectionView.backgroundColor = .clear
        collectionView.dataSource = self
        collectionView.delegate = self
        collectionView.keyboardDismissMode = .onDrag
        collectionView.register(MHCTileCell.self, forCellWithReuseIdentifier: MHCTileCell.reuseID)
        collectionView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(collectionView)
        NSLayoutConstraint.activate([
            collectionView.topAnchor.constraint(equalTo: (segmentScroll?.bottomAnchor ?? view.topAnchor), constant: 4),
            collectionView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            collectionView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            collectionView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }

    private func setupEmptyState() {
        emptyState.configure(icon: "magnifyingglass",
                             title: "No tiles found",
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

    // MARK: Filtering

    @objc private func applyFilter() {
        let query = (searchBar.text ?? "").trimmingCharacters(in: .whitespaces).lowercased()
        var result = allItems

        if segmented.selectedSegmentIndex > 0 {
            let suit = MHCTileSuit.allCases[segmented.selectedSegmentIndex - 1]
            result = result.filter { $0.suit == suit }
        }
        if !query.isEmpty {
            result = result.filter {
                $0.name.lowercased().contains(query) || $0.suit.rawValue.lowercased().contains(query)
            }
        }
        filtered = result
        emptyState.isHidden = !filtered.isEmpty
        collectionView.reloadData()
    }
}

// MARK: - Data source / delegate

extension MHCTileLibraryViewController: UICollectionViewDataSource, UICollectionViewDelegate {

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return filtered.count
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: MHCTileCell.reuseID, for: indexPath) as! MHCTileCell
        let tile = filtered[indexPath.item]
        let isFav = favorites.isFavorite(type: .tile, targetID: tile.code)
        cell.configure(tile: tile, isFavorite: isFav) { [weak self] in
            guard let self = self else { return }
            self.favorites.toggle(type: .tile, targetID: tile.code)
            collectionView.reloadItems(at: [indexPath])
        }
        return cell
    }

    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        MHCThemeManager.shared.tapFeedback()
        let tile = filtered[indexPath.item]
        let sheet = MHCTileDetailSheet(tile: tile) { [weak self] in
            self?.collectionView.reloadData()
        }
        present(sheet, animated: false)
    }
}

// MARK: - Search

extension MHCTileLibraryViewController: UISearchBarDelegate {
    func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) { applyFilter() }
    func searchBarSearchButtonClicked(_ searchBar: UISearchBar) { searchBar.resignFirstResponder() }
}
