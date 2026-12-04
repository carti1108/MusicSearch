//
//  WeatherRecommendationInteractor.swift
//  MusicSearch
//
//  Created by Kiseok on 3/4/26.
//

import UIKit
import CartiRIBsConcurrency
import MSDomain
import MSUtil
import FeatureWeatherRecommendationInterface
import WeatherRecommendationDomain

@MainActor
protocol WeatherRecommendationPresentable: Presentable {
	var listener: WeatherRecommendationPresentableListener? { get set }

	func update(weather: Weather, tracks: [Track])
	func showLoading(_ isShow: Bool)
	func showError(_ message: String?, isRetryable: Bool)
}

@MainActor
final class WeatherRecommendationInteractor: PresentableInteractor<WeatherRecommendationPresentable>, WeatherRecommendationInteractable, WeatherRecommendationPresentableListener {
	weak var router: WeatherRecommendationRouting?
	weak var listener: WeatherRecommendationListener?

	private let fetchMusicForWeatherUseCase: FetchMusicForWeatherUseCase
	private let fetchTrackDeepLinkUseCase: FetchTrackDeepLinkUseCase
	private let urlOpener: URLOpening
	private var loadTask: Task<Void, Never>?

	private var currentWeather: Weather = .init(
		temperature: 0.0,
		condition: .unknown,
		description: "",
		iconCode: "",
		cityName: ""
	)
	private var currentTracks: [Track] = []

	init(
		presenter: WeatherRecommendationPresentable,
		fetchMusicForWeatherUseCase: FetchMusicForWeatherUseCase,
		fetchTrackDeepLinkUseCase: FetchTrackDeepLinkUseCase,
		urlOpener: URLOpening
	) {
		self.fetchMusicForWeatherUseCase = fetchMusicForWeatherUseCase
		self.fetchTrackDeepLinkUseCase = fetchTrackDeepLinkUseCase
		self.urlOpener = urlOpener
		super.init(presenter: presenter)
		presenter.listener = self
	}

	func viewDidLoad() {
		guard self.currentTracks.isEmpty else {
			self.presenter.update(weather: self.currentWeather, tracks: self.currentTracks)
			return
		}
		self.loadData()
	}

	func didTapRefresh() {
		self.loadData()
	}

	func didSelectTrack(at index: Int) {
		guard index < self.currentTracks.count else { return }
		self.openMusicApp(for: self.currentTracks[index])
	}

	private func loadData() {
		self.loadTask?.cancel()
		self.presenter.showLoading(true)
		self.presenter.showError(nil, isRetryable: true)

		let fetchMusicForWeatherUseCase = self.fetchMusicForWeatherUseCase
		self.loadTask = Task { [weak self] in
			do {
				let result = try await fetchMusicForWeatherUseCase.execute()
				guard !Task.isCancelled, let self else { return }

				self.currentWeather = result.weather
				self.currentTracks = result.tracks

				self.presenter.update(weather: self.currentWeather, tracks: self.currentTracks)
				self.presenter.showLoading(false)
			} catch is CancellationError {
				return
			} catch {
				guard !Task.isCancelled, let self else { return }
				let isRetryable = (error as? WeatherError)?.isRetryable ?? true
				if let localized = error as? LocalizedError, let message = localized.errorDescription {
					self.presenter.showError(message, isRetryable: isRetryable)
				} else {
					self.presenter.showError("날씨 추천을 불러오지 못했습니다.", isRetryable: isRetryable)
				}
				self.presenter.showLoading(false)
			}
		}
	}

	private func openMusicApp(for track: Track) {
		let fetchTrackDeepLinkUseCase = self.fetchTrackDeepLinkUseCase
		let urlOpener = self.urlOpener
		Task {
			guard let url = await fetchTrackDeepLinkUseCase.execute(track: track) else { return }
			urlOpener.open(url)
		}
	}
}
