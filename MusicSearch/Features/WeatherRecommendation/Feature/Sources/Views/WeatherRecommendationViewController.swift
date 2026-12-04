//
//  WeatherRecommendationViewController.swift
//  MusicSearch
//
//  Created by Kiseok on 12/8/25.
//

import UIKit
import SwiftUI
import Kingfisher
import MSDesignSystem
import CartiRIBsConcurrency
import MSDomain
import MSUtil
import WeatherRecommendationDomain

@MainActor
protocol WeatherRecommendationPresentableListener: AnyObject {
	func viewDidLoad()
	func didTapRefresh()
	func didSelectTrack(at index: Int)
}

@MainActor
final class WeatherRecommendationViewController: UIViewController, ReuseIdentifiable, WeatherRecommendationPresentable, WeatherRecommendationViewControllable, ErrorPresentable {
	enum Section {
		case main
	}

	weak var listener: WeatherRecommendationPresentableListener?
	/// WTR-008 배경 전환 시간
	private static let backdropCrossfadeDuration: TimeInterval = 0.5
	private static let sectionTitle = "오늘 날씨와 어울리는 선곡 🎧"
	private static let weatherIconSide: CGFloat = 70
	private static let weatherContainerHeight: CGFloat = 240
	private static let carouselHeight: CGFloat = 450
	/// 카드 폭은 화면 폭의 65%, 이웃 카드와 40pt 겹친다.
	private static let carouselWidthRatio: CGFloat = 0.65
	private static let carouselOverlap: CGFloat = -40

	private let backdropHost = UIHostingController(rootView: DSBlurredBackdrop(.dark))
	/// 섹션 제목이 보일 때는 제목 아래, 숨겨져 있을 때는 날씨 영역 아래에 캐러셀을 붙인다 (숨긴 제목이 자리를 차지하지 않게).
	private lazy var carouselBelowHeader = self.collectionView.topAnchor.constraint(equalTo: self.sectionHeaderHost.view.bottomAnchor, constant: DSSpacing.md)
	private lazy var carouselBelowWeather = self.collectionView.topAnchor.constraint(equalTo: self.weatherContainerView.bottomAnchor, constant: DSSpacing.xl + DSSpacing.md)
	/// 내용이 작을 때는 240에 붙어 있도록 낮은 우선순위로 둔다.
	private lazy var weatherContainerPreferredHeight: NSLayoutConstraint = {
		let constraint = self.weatherContainerView.heightAnchor.constraint(equalToConstant: Self.weatherContainerHeight)
		constraint.priority = .defaultLow
		return constraint
	}()
	private let sectionHeaderHost = UIHostingController(rootView: DSSectionHeader(WeatherRecommendationViewController.sectionTitle))

	private let topGlowView: UIView = {
		let view = UIView()
		view.backgroundColor = .clear
		view.translatesAutoresizingMaskIntoConstraints = false
		return view
	}()

	private let bottomGlowView: UIView = {
		let view = UIView()
		view.backgroundColor = .clear
		view.translatesAutoresizingMaskIntoConstraints = false
		return view
	}()

	private let eyebrowLabel: UILabel = {
		let label = UILabel()
		label.text = ""
		label.isHidden = true
		label.translatesAutoresizingMaskIntoConstraints = false
		return label
	}()

	private let heroTitleLabel: UILabel = {
		let label = UILabel()
		label.text = ""
		label.font = DSTypography.displayLg.uiFont(compatibleWith: nil)
		label.textColor = DSColor.textPrimary.uiColor
		label.translatesAutoresizingMaskIntoConstraints = false
		return label
	}()

	private let heroSubtitleLabel: UILabel = {
		let label = UILabel()
		label.text = ""
		label.isHidden = true
		label.translatesAutoresizingMaskIntoConstraints = false
		return label
	}()

	private(set) var weatherContainerView: UIView = {
		let view = UIView()
		view.backgroundColor = .clear
		view.translatesAutoresizingMaskIntoConstraints = false
		return view
	}()

	private(set) var weatherInfoStack: UIStackView = {
		let stack = UIStackView()
		stack.axis = .vertical
		stack.spacing = DSSpacing.xs
		stack.alignment = .center
		stack.translatesAutoresizingMaskIntoConstraints = false
		return stack
	}()

	private let weatherIconImageView: UIImageView = {
		let iv = UIImageView()
		iv.contentMode = .scaleAspectFit
		iv.tintColor = DSColor.textPrimary.uiColor
		iv.translatesAutoresizingMaskIntoConstraints = false
		return iv
	}()

	private let tempLabel: UILabel = {
		let label = UILabel()
		label.font = DSTypography.displayXl.uiFont(compatibleWith: nil)
		label.adjustsFontForContentSizeCategory = true
		label.textColor = DSColor.textPrimary.uiColor
		label.textAlignment = .center
		return label
	}()

	private let descriptionLabel: UILabel = {
		let label = UILabel()
		label.font = DSTypography.titleMd.uiFont(compatibleWith: nil)
		label.adjustsFontForContentSizeCategory = true
		label.textColor = DSColor.textPrimary.uiColor
		label.textAlignment = .center
		return label
	}()

	private let locationLabel: UILabel = {
		let label = UILabel()
		label.font = DSTypography.bodySm.uiFont(compatibleWith: nil)
		label.adjustsFontForContentSizeCategory = true
		label.textColor = DSColor.textSecondary.uiColor
		label.textAlignment = .center
		return label
	}()

	var lastPresentedErrorMessage: String?
	private(set) var isShowingLoading = false

	private lazy var scrollView: UIScrollView = {
		let scrollView = UIScrollView()
		scrollView.showsVerticalScrollIndicator = false
		scrollView.showsHorizontalScrollIndicator = false
		scrollView.translatesAutoresizingMaskIntoConstraints = false
		scrollView.showsVerticalScrollIndicator = false
		return scrollView
	}()

	private let contentView: UIView = {
		let view = UIView()
		view.translatesAutoresizingMaskIntoConstraints = false
		return view
	}()

	private(set) lazy var collectionView: UICollectionView = {
		let layout = self.createCarouselLayout()
		let cv = UICollectionView(frame: .zero, collectionViewLayout: layout)
		cv.showsVerticalScrollIndicator = false
		cv.showsHorizontalScrollIndicator = false
		cv.backgroundColor = .clear
		cv.showsVerticalScrollIndicator = false
		cv.showsHorizontalScrollIndicator = false
		cv.isScrollEnabled = false
		cv.clipsToBounds = false
		cv.register(TrackCardCell.self, forCellWithReuseIdentifier: TrackCardCell.reuseIdentifier)
		cv.delegate = self
		cv.translatesAutoresizingMaskIntoConstraints = false
		return cv
	}()

	private lazy var refreshControl: UIRefreshControl = {
		let control = UIRefreshControl()
		control.addTarget(self, action: #selector(handleRefresh), for: .valueChanged)
		return control
	}()

	private var dataSource: UICollectionViewDiffableDataSource<Section, Track>?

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
		self.listener?.viewDidLoad()
	}

	override func viewDidLayoutSubviews() {
		super.viewDidLayoutSubviews()
		self.topGlowView.layer.cornerRadius = self.topGlowView.bounds.height / 2
		self.bottomGlowView.layer.cornerRadius = self.bottomGlowView.bounds.height / 2
	}

	func update(weather: Weather, tracks: [Track]) {
		self.tempLabel.text = "\(Int(weather.temperature))°"
		self.descriptionLabel.text = weather.description
		self.locationLabel.text = weather.cityName
		self.weatherIconImageView.image = UIImage(systemName: self.iconName(for: weather.condition))

		let backdrop = WeatherDesignMapping.backdrop(for: weather.condition)
		UIView.transition(with: self.backdropHost.view, duration: Self.backdropCrossfadeDuration, options: .transitionCrossDissolve) {
			self.backdropHost.rootView = DSBlurredBackdrop(backdrop)
		}

		self.animateWeatherIcon(for: weather.condition)

		self.weatherContainerView.backgroundColor = .clear

		self.setSectionHeaderVisible(true)

		var snapshot = NSDiffableDataSourceSnapshot<Section, Track>()
		snapshot.appendSections([.main])
		snapshot.appendItems(tracks)
		self.dataSource?.apply(snapshot, animatingDifferences: true)
	}

	func showLoading(_ isShow: Bool) {
		self.isShowingLoading = isShow
		if isShow {
			if !self.refreshControl.isRefreshing {
				self.refreshControl.beginRefreshing()
				if self.scrollView.contentOffset.y >= -self.scrollView.adjustedContentInset.top {
					let yOffset = -self.scrollView.adjustedContentInset.top - self.refreshControl.frame.height
					self.scrollView.setContentOffset(CGPoint(x: 0, y: yOffset), animated: true)
				}
			}
		} else {
			self.refreshControl.endRefreshing()
		}
	}

	func showError(_ message: String?, isRetryable: Bool) {
		self.presentErrorIfNeeded(message, onRetry: isRetryable ? { [weak self] in
			self?.listener?.didTapRefresh()
		} : nil)
	}

	private func iconName(for condition: WeatherCondition) -> String {
		switch condition {
		case .thunderstorm:
			return "cloud.bolt.fill"
		case .drizzle:
			return "cloud.drizzle.fill"
		case .rain:
			return "cloud.rain.fill"
		case .snow:
			return "cloud.snow.fill"
		case .atmosphere:
			return "cloud.fog.fill"
		case .clear:
			return "sun.max.fill"
		case .clouds:
			return "cloud.fill"
		case .unknown:
			return "questionmark.circle.fill"
		}
	}

	private func animateWeatherIcon(for condition: WeatherCondition) {
		if #available(iOS 17.0, *) {
			self.weatherIconImageView.removeAllSymbolEffects()

			switch condition {
			case .thunderstorm:
				self.weatherIconImageView.addSymbolEffect(.pulse.byLayer, options: .repeating)
				self.weatherIconImageView.addSymbolEffect(.bounce.byLayer, options: .repeating)

			case .drizzle:
				self.weatherIconImageView.addSymbolEffect(.variableColor.iterative.reversing, options: .repeating)

			case .rain:
				self.weatherIconImageView.addSymbolEffect(.variableColor.cumulative, options: .repeating)
				self.weatherIconImageView.addSymbolEffect(.bounce.down, options: .repeating)

			case .snow:
				self.weatherIconImageView.addSymbolEffect(.bounce.down, options: .repeating.speed(0.5))

			case .atmosphere:
				self.weatherIconImageView.addSymbolEffect(.variableColor.iterative.reversing, options: .repeating)

			case .clear:
				self.weatherIconImageView.addSymbolEffect(.pulse, options: .repeating)

			case .clouds, .unknown:
				break
			}
		}
	}

	private func setupView() {
		self.view.backgroundColor = DSColor.backgroundBase.uiColor
		self.dsEmbed(self.backdropHost)
		self.view.sendSubviewToBack(self.backdropHost.view)

		self.navigationItem.title = "Home"

		self.scrollView.refreshControl = self.refreshControl
		self.view.addSubview(self.topGlowView)
		self.view.addSubview(self.bottomGlowView)
		self.view.addSubview(self.scrollView)
		self.scrollView.addSubview(self.contentView)

		self.contentView.addSubview(self.eyebrowLabel)
		self.contentView.addSubview(self.heroTitleLabel)
		self.contentView.addSubview(self.heroSubtitleLabel)
		self.contentView.addSubview(self.weatherContainerView)
		self.weatherContainerView.addSubview(self.weatherInfoStack)

		self.weatherInfoStack.addArrangedSubview(self.weatherIconImageView)
		self.weatherInfoStack.addArrangedSubview(self.tempLabel)
		self.weatherInfoStack.addArrangedSubview(self.descriptionLabel)
		self.weatherInfoStack.addArrangedSubview(self.locationLabel)

		self.weatherInfoStack.setCustomSpacing(DSSpacing.xs, after: self.weatherIconImageView)

		// 섹션 제목은 내용 높이만큼만 차지해야 캐러셀이 바로 아래에 붙는다.
		self.sectionHeaderHost.dsHugContentHeight()
		self.dsEmbed(self.sectionHeaderHost, in: self.contentView)
		self.contentView.addSubview(self.collectionView)
		self.setSectionHeaderVisible(false)
	}

	private func setSectionHeaderVisible(_ isVisible: Bool) {
		self.sectionHeaderHost.view.isHidden = !isVisible
		self.carouselBelowWeather.isActive = !isVisible
		self.carouselBelowHeader.isActive = isVisible
	}

	@objc private func handleRefresh() {
		self.listener?.didTapRefresh()
	}

	private func setupConstraints() {
		NSLayoutConstraint.activate([
			self.backdropHost.view.topAnchor.constraint(equalTo: self.view.topAnchor),
			self.backdropHost.view.leadingAnchor.constraint(equalTo: self.view.leadingAnchor),
			self.backdropHost.view.trailingAnchor.constraint(equalTo: self.view.trailingAnchor),
			self.backdropHost.view.bottomAnchor.constraint(equalTo: self.view.bottomAnchor),

			self.topGlowView.topAnchor.constraint(equalTo: self.view.topAnchor, constant: -120),
			self.topGlowView.leadingAnchor.constraint(equalTo: self.view.leadingAnchor, constant: -80),
			self.topGlowView.widthAnchor.constraint(equalToConstant: 260),
			self.topGlowView.heightAnchor.constraint(equalToConstant: 260),

			self.bottomGlowView.trailingAnchor.constraint(equalTo: self.view.trailingAnchor, constant: 100),
			self.bottomGlowView.bottomAnchor.constraint(equalTo: self.view.bottomAnchor, constant: 120),
			self.bottomGlowView.widthAnchor.constraint(equalToConstant: 300),
			self.bottomGlowView.heightAnchor.constraint(equalToConstant: 300),

			self.scrollView.topAnchor.constraint(equalTo: self.view.topAnchor),
			self.scrollView.leadingAnchor.constraint(equalTo: self.view.leadingAnchor),
			self.scrollView.trailingAnchor.constraint(equalTo: self.view.trailingAnchor),
			self.scrollView.bottomAnchor.constraint(equalTo: self.view.bottomAnchor),

			self.contentView.topAnchor.constraint(equalTo: self.scrollView.topAnchor),
			self.contentView.leadingAnchor.constraint(equalTo: self.scrollView.leadingAnchor),
			self.contentView.trailingAnchor.constraint(equalTo: self.scrollView.trailingAnchor),
			self.contentView.bottomAnchor.constraint(equalTo: self.scrollView.bottomAnchor),
			self.contentView.widthAnchor.constraint(equalTo: self.scrollView.widthAnchor),

			self.eyebrowLabel.topAnchor.constraint(equalTo: self.contentView.safeAreaLayoutGuide.topAnchor, constant: DSSpacing.lg),
			self.eyebrowLabel.leadingAnchor.constraint(equalTo: self.contentView.leadingAnchor, constant: DSSpacing.lg),
			self.eyebrowLabel.trailingAnchor.constraint(equalTo: self.contentView.trailingAnchor, constant: -DSSpacing.lg),

			self.heroTitleLabel.topAnchor.constraint(equalTo: self.eyebrowLabel.bottomAnchor, constant: DSSpacing.xs),
			self.heroTitleLabel.leadingAnchor.constraint(equalTo: self.contentView.leadingAnchor, constant: DSSpacing.lg),
			self.heroTitleLabel.trailingAnchor.constraint(equalTo: self.contentView.trailingAnchor, constant: -DSSpacing.lg),

			self.heroSubtitleLabel.topAnchor.constraint(equalTo: self.heroTitleLabel.bottomAnchor, constant: DSSpacing.xs),
			self.heroSubtitleLabel.leadingAnchor.constraint(equalTo: self.contentView.leadingAnchor, constant: DSSpacing.lg),
			self.heroSubtitleLabel.trailingAnchor.constraint(equalTo: self.contentView.trailingAnchor, constant: -DSSpacing.lg),

			self.weatherContainerView.topAnchor.constraint(equalTo: self.heroSubtitleLabel.bottomAnchor, constant: DSSpacing.lg),
			self.weatherContainerView.leadingAnchor.constraint(equalTo: self.contentView.leadingAnchor, constant: DSSpacing.md),
			self.weatherContainerView.trailingAnchor.constraint(equalTo: self.contentView.trailingAnchor, constant: -DSSpacing.md),
			// 기본 240, 접근성 큰 글자로 내용이 커지면 영역도 늘어나 아래 섹션 제목과 겹치지 않는다.
			self.weatherContainerView.heightAnchor.constraint(greaterThanOrEqualToConstant: Self.weatherContainerHeight),
			self.weatherContainerPreferredHeight,

			self.weatherInfoStack.centerXAnchor.constraint(equalTo: self.weatherContainerView.centerXAnchor),
			self.weatherInfoStack.centerYAnchor.constraint(equalTo: self.weatherContainerView.centerYAnchor),
			self.weatherInfoStack.topAnchor.constraint(greaterThanOrEqualTo: self.weatherContainerView.topAnchor),
			self.weatherInfoStack.bottomAnchor.constraint(lessThanOrEqualTo: self.weatherContainerView.bottomAnchor),

			self.weatherIconImageView.widthAnchor.constraint(equalToConstant: Self.weatherIconSide),
			self.weatherIconImageView.heightAnchor.constraint(equalToConstant: Self.weatherIconSide),

			self.sectionHeaderHost.view.topAnchor.constraint(equalTo: self.weatherContainerView.bottomAnchor, constant: DSSpacing.xl),
			self.sectionHeaderHost.view.leadingAnchor.constraint(equalTo: self.contentView.leadingAnchor, constant: DSSpacing.lg),
			self.sectionHeaderHost.view.trailingAnchor.constraint(equalTo: self.contentView.trailingAnchor, constant: -DSSpacing.lg),

			self.collectionView.leadingAnchor.constraint(equalTo: self.contentView.leadingAnchor),
			self.collectionView.trailingAnchor.constraint(equalTo: self.contentView.trailingAnchor),
			self.collectionView.heightAnchor.constraint(equalToConstant: Self.carouselHeight),
			self.collectionView.bottomAnchor.constraint(equalTo: self.contentView.bottomAnchor, constant: -DSSpacing.md)
		])
	}

	private func configureDataSource() {
		self.dataSource = UICollectionViewDiffableDataSource<Section, Track>(
			collectionView: self.collectionView
		) { [weak self] _, indexPath, track in
			guard let self,
					let cell = self.collectionView.dequeueReusableCell(
					withReuseIdentifier: TrackCardCell.reuseIdentifier,
				for: indexPath
			) as? TrackCardCell else {
				return UICollectionViewCell()
			}
			cell.configure(with: track)
			return cell
		}
	}

	private func createCarouselLayout() -> UICollectionViewLayout {
		return UICollectionViewCompositionalLayout { _, env in
			let itemSize = NSCollectionLayoutSize(
				widthDimension: .fractionalWidth(1.0),
				heightDimension: .fractionalHeight(1.0)
			)
			let item = NSCollectionLayoutItem(layoutSize: itemSize)
			let groupWidth = env.container.contentSize.width * Self.carouselWidthRatio
			let groupSize = NSCollectionLayoutSize(
				widthDimension: .absolute(groupWidth),
				heightDimension: .fractionalHeight(1.0)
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
}

extension WeatherRecommendationViewController: UICollectionViewDelegate {
	func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
		self.listener?.didSelectTrack(at: indexPath.item)
	}
}

extension WeatherRecommendationViewController: UICollectionViewDataSourcePrefetching {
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
