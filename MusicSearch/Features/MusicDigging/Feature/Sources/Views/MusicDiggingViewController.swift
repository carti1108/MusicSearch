//
//  MusicDiggingViewController.swift
//  MusicSearch
//
//  Created by Kiseok on 12/11/25.
//

import UIKit
import SwiftUI
import Kingfisher
import MSDesignSystem
import CartiRIBsConcurrency
import MSDomain
import MSUtil

@MainActor
protocol MusicDiggingPresentableListener: AnyObject {
	func viewDidAppear()
	func didTapRetry()
	func didTapSeedTrack()
	func didSelectRecommendation(at indexPath: IndexPath)
}

@MainActor
final class MusicDiggingViewController: UIViewController, MusicDiggingPresentable, MusicDiggingViewControllable, LoadingPresentable, ErrorPresentable {
	enum Section { case recommendations }

	weak var listener: MusicDiggingPresentableListener?
	var lastPresentedErrorMessage: String?

	private var dataSource: UICollectionViewDiffableDataSource<Section, Track>!

	private let scrollView: UIScrollView = {
		let sv = UIScrollView()
		sv.showsVerticalScrollIndicator = false
		sv.alwaysBounceVertical = true
		sv.translatesAutoresizingMaskIntoConstraints = false
		return sv
	}()

	private let contentView: UIView = {
		let view = UIView()
		view.translatesAutoresizingMaskIntoConstraints = false
		return view
	}()

	let seedTrackView = SeedTrackView()

	/// 캐러셀 카드 크기 (TrackCard overlay medium)
	private static let carouselCardSize = DSTrackCard.frameSize(layout: .overlay, size: .medium)
	/// 캐러셀 카드끼리 살짝 겹치게 한다.
	private static let carouselOverlap: CGFloat = -10
	private static let backdropCrossfadeDuration: TimeInterval = 0.5
	private static let seedCrossfadeDuration: TimeInterval = 0.3

	private let backdropHost = UIHostingController(rootView: DSBlurredBackdrop(.dark))

	private let eyebrowLabel: UILabel = {
		let label = UILabel()
		label.text = ""
		label.isHidden = true
		label.translatesAutoresizingMaskIntoConstraints = false
		return label
	}()

	private let titleLabel: UILabel = {
		let label = UILabel()
		label.text = "Digging"
		label.font = DSTypography.displayLg.uiFont(compatibleWith: nil)
		label.adjustsFontForContentSizeCategory = true
		label.textColor = DSColor.textPrimary.uiColor
		label.translatesAutoresizingMaskIntoConstraints = false
		return label
	}()

	private let sectionTitleLabel: UILabel = {
		let label = UILabel()
		label.text = ""
		label.isHidden = true
		label.translatesAutoresizingMaskIntoConstraints = false
		return label
	}()

	private let loadingIndicator: UIActivityIndicatorView = {
		let indicator = UIActivityIndicatorView(style: .medium)
		indicator.hidesWhenStopped = true
		indicator.translatesAutoresizingMaskIntoConstraints = false
		return indicator
	}()

	var loadingIndicatorView: UIActivityIndicatorView { self.loadingIndicator }

	private(set) lazy var collectionView: UICollectionView = {
		let layout = self.createCarouselLayout()
		let cv = UICollectionView(frame: .zero, collectionViewLayout: layout)
		cv.showsVerticalScrollIndicator = false
		cv.showsHorizontalScrollIndicator = false
		cv.backgroundColor = .clear
		cv.isScrollEnabled = false
		cv.register(TrackCarouselCell.self, forCellWithReuseIdentifier: TrackCarouselCell.reuseIdentifier)
		cv.delegate = self
		cv.translatesAutoresizingMaskIntoConstraints = false
		return cv
	}()

	init() {
		super.init(nibName: nil, bundle: nil)
	}

	required init?(coder: NSCoder) {
		fatalError("init(coder:) has not been implemented")
	}

	override func viewDidLoad() {
		super.viewDidLoad()
		self.setupView()
		self.setupConstraints()
		self.configureDataSource()
		self.collectionView.prefetchDataSource = self
	}

	override func viewDidAppear(_ animated: Bool) {
		super.viewDidAppear(animated)
		self.listener?.viewDidAppear()
	}

	func updateSeedTrack(_ track: Track) {
		UIView.transition(with: self.seedTrackView, duration: Self.seedCrossfadeDuration, options: .transitionCrossDissolve) {
			self.seedTrackView.configure(with: track)
		}

		UIView.transition(with: self.backdropHost.view, duration: Self.backdropCrossfadeDuration, options: .transitionCrossDissolve) {
			self.backdropHost.rootView = DSBlurredBackdrop(.artwork(.remote(track.imageURL)))
		}
	}

	func updateRecommendations(_ tracks: [Track]) {
		var snapshot = NSDiffableDataSourceSnapshot<Section, Track>()
		snapshot.appendSections([.recommendations])
		snapshot.appendItems(tracks)
		self.dataSource.apply(snapshot, animatingDifferences: true)

		if !tracks.isEmpty {
			self.collectionView.scrollToItem(at: IndexPath(item: 0, section: 0), at: .left, animated: true)
		}
	}

	func showLoading(_ isShow: Bool) {
		self.setLoading(isShow)
		self.collectionView.isHidden = isShow
		self.collectionView.isUserInteractionEnabled = !isShow
	}

	func showError(_ message: String?) {
		self.presentErrorIfNeeded(message, onRetry: { [weak self] in
			self?.listener?.didTapRetry()
		})
	}

	private func setupView() {
		self.view.backgroundColor = DSColor.backgroundBase.uiColor

		self.addChild(self.backdropHost)
		self.backdropHost.view.backgroundColor = .clear
		self.backdropHost.view.translatesAutoresizingMaskIntoConstraints = false
		self.view.insertSubview(self.backdropHost.view, at: 0)
		self.backdropHost.didMove(toParent: self)

		self.view.addSubview(self.scrollView)
		self.scrollView.addSubview(self.contentView)

		self.contentView.addSubview(self.eyebrowLabel)
		self.contentView.addSubview(self.titleLabel)
		self.contentView.addSubview(self.seedTrackView)
		self.contentView.addSubview(self.sectionTitleLabel)
		self.contentView.addSubview(self.collectionView)
		self.contentView.addSubview(self.loadingIndicator)

		self.seedTrackView.translatesAutoresizingMaskIntoConstraints = false
		self.seedTrackView.onTap = { [weak self] in
			self?.listener?.didTapSeedTrack()
		}
	}

	private func setupConstraints() {
		NSLayoutConstraint.activate([
			self.backdropHost.view.topAnchor.constraint(equalTo: self.view.topAnchor),
			self.backdropHost.view.leadingAnchor.constraint(equalTo: self.view.leadingAnchor),
			self.backdropHost.view.trailingAnchor.constraint(equalTo: self.view.trailingAnchor),
			self.backdropHost.view.bottomAnchor.constraint(equalTo: self.view.bottomAnchor),

			self.scrollView.topAnchor.constraint(equalTo: self.view.topAnchor),
			self.scrollView.leadingAnchor.constraint(equalTo: self.view.leadingAnchor),
			self.scrollView.trailingAnchor.constraint(equalTo: self.view.trailingAnchor),
			self.scrollView.bottomAnchor.constraint(equalTo: self.view.bottomAnchor),

			self.contentView.topAnchor.constraint(equalTo: self.scrollView.topAnchor),
			self.contentView.leadingAnchor.constraint(equalTo: self.scrollView.leadingAnchor),
			self.contentView.trailingAnchor.constraint(equalTo: self.scrollView.trailingAnchor),
			self.contentView.bottomAnchor.constraint(equalTo: self.scrollView.bottomAnchor),
			self.contentView.widthAnchor.constraint(equalTo: self.scrollView.widthAnchor),

			self.eyebrowLabel.topAnchor.constraint(equalTo: self.contentView.safeAreaLayoutGuide.topAnchor, constant: DSSpacing.md),
			self.eyebrowLabel.leadingAnchor.constraint(equalTo: self.contentView.leadingAnchor, constant: DSSpacing.lg),
			self.eyebrowLabel.trailingAnchor.constraint(equalTo: self.contentView.trailingAnchor, constant: -DSSpacing.lg),

			self.titleLabel.topAnchor.constraint(equalTo: self.eyebrowLabel.bottomAnchor, constant: DSSpacing.xs),
			self.titleLabel.leadingAnchor.constraint(equalTo: self.contentView.leadingAnchor, constant: DSSpacing.lg),
			self.titleLabel.trailingAnchor.constraint(equalTo: self.contentView.trailingAnchor, constant: -DSSpacing.lg),

			self.seedTrackView.topAnchor.constraint(equalTo: self.titleLabel.bottomAnchor, constant: DSSpacing.md),
			self.seedTrackView.leadingAnchor.constraint(equalTo: self.contentView.leadingAnchor),
			self.seedTrackView.trailingAnchor.constraint(equalTo: self.contentView.trailingAnchor),

			self.sectionTitleLabel.topAnchor.constraint(equalTo: self.seedTrackView.bottomAnchor, constant: DSSpacing.md),
			self.sectionTitleLabel.leadingAnchor.constraint(equalTo: self.contentView.leadingAnchor, constant: DSSpacing.lg),
			self.sectionTitleLabel.trailingAnchor.constraint(equalTo: self.contentView.trailingAnchor, constant: -DSSpacing.lg),

			self.collectionView.topAnchor.constraint(equalTo: self.sectionTitleLabel.bottomAnchor, constant: DSSpacing.md),
			self.collectionView.leadingAnchor.constraint(equalTo: self.contentView.leadingAnchor),
			self.collectionView.trailingAnchor.constraint(equalTo: self.contentView.trailingAnchor),
			self.collectionView.heightAnchor.constraint(equalToConstant: Self.carouselCardSize.height),
			self.collectionView.bottomAnchor.constraint(equalTo: self.contentView.bottomAnchor, constant: -DSSpacing.lg),

			self.loadingIndicator.centerXAnchor.constraint(equalTo: self.collectionView.centerXAnchor),
			self.loadingIndicator.centerYAnchor.constraint(equalTo: self.collectionView.centerYAnchor)
		])
	}

	private func createCarouselLayout() -> UICollectionViewLayout {
		return UICollectionViewCompositionalLayout { _, _ in
			let itemSize = NSCollectionLayoutSize(
				widthDimension: .fractionalWidth(1.0),
				heightDimension: .fractionalHeight(1.0)
			)
			let item = NSCollectionLayoutItem(layoutSize: itemSize)

			let groupSize = NSCollectionLayoutSize(
				widthDimension: .absolute(Self.carouselCardSize.width),
				heightDimension: .absolute(Self.carouselCardSize.height)
			)
			let group = NSCollectionLayoutGroup.horizontal(layoutSize: groupSize, subitems: [item])

			let section = NSCollectionLayoutSection(group: group)
			section.orthogonalScrollingBehavior = .groupPagingCentered
			section.interGroupSpacing = Self.carouselOverlap

			section.visibleItemsInvalidationHandler = { items, offset, environment in
				let containerWidth = environment.container.contentSize.width
				let centerX = offset.x + (containerWidth / 2.0)

				items.forEach { item in
					let coverFlow = DSCoverFlow.transform(
						itemMidX: item.frame.midX,
						centerX: centerX,
						containerWidth: containerWidth
					)
					item.transform3D = coverFlow.transform3D
					item.alpha = coverFlow.alpha
					item.zIndex = coverFlow.zIndex
				}
			}
			return section
		}
	}

	private func configureDataSource() {
		self.dataSource = UICollectionViewDiffableDataSource<Section, Track>(
			collectionView: self.collectionView
		) {
			collectionView, indexPath, track in
			guard let cell = collectionView.dequeueReusableCell(
				withReuseIdentifier: TrackCarouselCell.reuseIdentifier,
				for: indexPath
			) as? TrackCarouselCell else {
				return UICollectionViewCell()
			}
			cell.configure(with: track)
			return cell
		}
	}
}

extension MusicDiggingViewController: UICollectionViewDelegate {
	func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
		self.listener?.didSelectRecommendation(at: indexPath)
	}
}

extension MusicDiggingViewController: UICollectionViewDataSourcePrefetching {
	func collectionView(_ collectionView: UICollectionView, prefetchItemsAt indexPaths: [IndexPath]) {
		let urls = indexPaths.compactMap { indexPath -> URL? in
			guard let track = self.dataSource?.itemIdentifier(for: indexPath) else { return nil }
			return track.imageURL
		}
		ImagePrefetcher(urls: urls).start()
	}

	func collectionView(_ collectionView: UICollectionView, cancelPrefetchingForItemsAt indexPaths: [IndexPath]) {
		let urls = indexPaths.compactMap { indexPath -> URL? in
			guard let track = self.dataSource?.itemIdentifier(for: indexPath) else { return nil }
			return track.imageURL
		}
		ImagePrefetcher(urls: urls).stop()
	}
}
