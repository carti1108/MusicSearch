//
//  TrackSearchViewController.swift
//  MusicSearch
//
//  Created by Kiseok on 12/13/25.
//

import UIKit
import SwiftUI
import Kingfisher
import MSDesignSystem
import CartiRIBsConcurrency
import MSDomain
import MSUtil

@MainActor
protocol TrackSearchPresentableListener: AnyObject {
	func didUpdateSearchText(_ keyword: String)
	func didTapRetry()
	func didSelectTrack(_ track: Track)
	func didReachListBottom()
}

@MainActor
final class TrackSearchViewController: UIViewController, TrackSearchPresentable, TrackSearchViewControllable, UISearchResultsUpdating, UICollectionViewDelegate, LoadingPresentable, ErrorPresentable {
	enum Section { case main }

	weak var listener: TrackSearchPresentableListener?
	var lastPresentedErrorMessage: String?

	private var dataSource: UICollectionViewDiffableDataSource<Section, Track>!

	/// 시스템 검색바 (ADR-0009). 플레이스홀더는 SRC-009 문구.
	private let searchController: UISearchController = {
		let controller = UISearchController(searchResultsController: nil)
		controller.obscuresBackgroundDuringPresentation = false
		controller.searchBar.autocapitalizationType = .none
		controller.searchBar.placeholder = "아티스트, 곡 제목 검색"
		return controller
	}()

	private(set) var titleLabel: UILabel = {
		let label = UILabel()
		label.text = "Discover"
		label.font = DSTypography.displayLg.uiFont(compatibleWith: nil)
		label.adjustsFontForContentSizeCategory = true
		label.textColor = DSColor.textPrimary.uiColor
		label.accessibilityTraits = .header
		// 제목은 글자 높이만큼만 차지해야 목록이 바로 아래에 붙는다 (늘어나면 글자가 가운데로 감).
		label.setContentHuggingPriority(.required, for: .vertical)
		label.setContentCompressionResistancePriority(.required, for: .vertical)
		label.translatesAutoresizingMaskIntoConstraints = false
		return label
	}()

	private let emptyHost = UIHostingController(
		rootView: DSEmptyState(
			icon: .search,
			title: TrackSearchViewController.emptyTitle,
			message: TrackSearchViewController.emptyMessage
		)
	)

	/// SRC-009 빈 결과 문구
	private static let emptyTitle = "검색 결과가 없습니다."
	private static let emptyMessage = "다른 키워드로 탐색해보세요."

	private lazy var collectionView: UICollectionView = {
		var config = UICollectionLayoutListConfiguration(appearance: .plain)
		config.backgroundColor = .clear
		config.showsSeparators = false
		let layout = UICollectionViewCompositionalLayout.list(using: config)

		let cv = UICollectionView(frame: .zero, collectionViewLayout: layout)
		cv.showsVerticalScrollIndicator = false
		cv.showsHorizontalScrollIndicator = false
		cv.backgroundColor = .clear
		cv.keyboardDismissMode = .onDrag
		cv.translatesAutoresizingMaskIntoConstraints = false
		cv.delegate = self
		cv.register(TrackListCell.self, forCellWithReuseIdentifier: TrackListCell.reuseIdentifier)
		return cv
	}()

	private let loadingIndicator: UIActivityIndicatorView = {
		let view = UIActivityIndicatorView(style: .medium)
		view.hidesWhenStopped = true
		view.translatesAutoresizingMaskIntoConstraints = false
		return view
	}()

	var loadingIndicatorView: UIActivityIndicatorView { self.loadingIndicator }

	init() {
		super.init(nibName: nil, bundle: nil)
	}

	required init?(coder: NSCoder) {
		fatalError("init(coder:) has not been implemented")
	}

	override func viewDidLoad() {
		super.viewDidLoad()
		self.setupUI()
		self.configureDataSource()
		self.collectionView.prefetchDataSource = self
	}

	func updateTracks(_ tracks: [Track]) {
		var snapshot = NSDiffableDataSourceSnapshot<Section, Track>()
		snapshot.appendSections([.main])
		var seen = Set<Track>()
		let uniqueTracks = tracks.filter { seen.insert($0).inserted }
		snapshot.appendItems(uniqueTracks)
		self.dataSource.apply(snapshot, animatingDifferences: true)

		let hasText = !(self.searchController.searchBar.text?.isEmpty ?? true)
		self.emptyHost.view.isHidden = !(hasText && uniqueTracks.isEmpty)
	}

	func showLoading(_ isShow: Bool) {
		self.setLoading(isShow)
		if isShow {
			self.emptyHost.view.isHidden = true
		}
	}

	func showError(_ message: String?) {
		self.presentErrorIfNeeded(message, onRetry: { [weak self] in
			self?.listener?.didTapRetry()
		})
	}

	private func setupUI() {
		self.navigationItem.title = "검색"
		self.tabBarItem.title = "Search"
		self.view.backgroundColor = DSColor.backgroundBase.uiColor

		self.searchController.searchResultsUpdater = self
		self.navigationItem.searchController = self.searchController
		self.navigationItem.hidesSearchBarWhenScrolling = false

		self.view.addSubview(self.titleLabel)
		self.embed(self.emptyHost)
		self.emptyHost.view.isHidden = true

		self.view.addSubview(self.collectionView)
		self.view.addSubview(self.loadingIndicator)
		self.view.bringSubviewToFront(self.emptyHost.view)

		NSLayoutConstraint.activate([
			self.titleLabel.topAnchor.constraint(equalTo: self.view.safeAreaLayoutGuide.topAnchor, constant: DSSpacing.sm),
			self.titleLabel.leadingAnchor.constraint(equalTo: self.view.leadingAnchor, constant: DSSpacing.lg),
			self.titleLabel.trailingAnchor.constraint(equalTo: self.view.trailingAnchor, constant: -DSSpacing.lg),

			self.collectionView.topAnchor.constraint(equalTo: self.titleLabel.bottomAnchor, constant: DSSpacing.md),
			self.collectionView.leadingAnchor.constraint(equalTo: self.view.leadingAnchor),
			self.collectionView.trailingAnchor.constraint(equalTo: self.view.trailingAnchor),
			self.collectionView.bottomAnchor.constraint(equalTo: self.view.bottomAnchor),

			self.loadingIndicator.centerXAnchor.constraint(equalTo: self.view.centerXAnchor),
			self.loadingIndicator.centerYAnchor.constraint(equalTo: self.view.centerYAnchor),

			self.emptyHost.view.topAnchor.constraint(equalTo: self.collectionView.topAnchor),
			self.emptyHost.view.leadingAnchor.constraint(equalTo: self.view.leadingAnchor, constant: DSSpacing.lg),
			self.emptyHost.view.trailingAnchor.constraint(equalTo: self.view.trailingAnchor, constant: -DSSpacing.lg),
			self.emptyHost.view.bottomAnchor.constraint(equalTo: self.view.safeAreaLayoutGuide.bottomAnchor)
		])
	}

	private func embed(_ host: UIViewController) {
		self.addChild(host)
		host.view.backgroundColor = .clear
		host.view.translatesAutoresizingMaskIntoConstraints = false
		self.view.addSubview(host.view)
		host.didMove(toParent: self)
	}

	func updateSearchResults(for searchController: UISearchController) {
		guard let text = searchController.searchBar.text else { return }
		self.listener?.didUpdateSearchText(text)
	}

	private func configureDataSource() {
		self.dataSource = UICollectionViewDiffableDataSource<Section, Track>(
			collectionView: self.collectionView
		) { collectionView, indexPath, track in
			guard let cell = collectionView.dequeueReusableCell(
				withReuseIdentifier: TrackListCell.reuseIdentifier,
				for: indexPath
			) as? TrackListCell else {
				return UICollectionViewCell()
			}
			cell.configure(with: track)
			return cell
		}
	}

	func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
		collectionView.deselectItem(at: indexPath, animated: true)
		guard let track = self.dataSource.itemIdentifier(for: indexPath) else { return }
		self.listener?.didSelectTrack(track)
	}

	func scrollViewDidScroll(_ scrollView: UIScrollView) {
		let offsetY = scrollView.contentOffset.y
		let contentHeight = scrollView.contentSize.height
		let height = scrollView.frame.size.height

		if offsetY > contentHeight - (height * 2) {
			self.listener?.didReachListBottom()
		}
	}
}

extension TrackSearchViewController: UICollectionViewDataSourcePrefetching {
	func collectionView(_ collectionView: UICollectionView, prefetchItemsAt indexPaths: [IndexPath]) {
		let urls = indexPaths.compactMap { indexPath -> URL? in
			guard let track = self.dataSource.itemIdentifier(for: indexPath) else { return nil }
			return track.thumbnailURL ?? track.imageURL
		}
		ImagePrefetcher(urls: urls).start()
	}

	func collectionView(_ collectionView: UICollectionView, cancelPrefetchingForItemsAt indexPaths: [IndexPath]) {
		let urls = indexPaths.compactMap { indexPath -> URL? in
			guard let track = self.dataSource.itemIdentifier(for: indexPath) else { return nil }
			return track.thumbnailURL ?? track.imageURL
		}
		ImagePrefetcher(urls: urls).stop()
	}
}
