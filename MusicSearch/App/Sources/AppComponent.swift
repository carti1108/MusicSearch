//
//  AppComponent.swift
//  MusicSearch
//
//  Created by Kiseok on 12/9/25.
//

import Foundation
import NetworkLayer
import CoreLocation
import MSDomain
import MSInfrastructure
import MSUtil
import ChartData
import TrackSearchData
import WeatherRecommendationData
import WeatherRecommendationDomain
import TrackSearchDomain
import ChartDomain
import MusicDiggingDomain
import MusicDiggingData
import ArchiveDomain
import ArchiveData
import SwiftData

@MainActor
final class AppComponent: RootDependency {

	let networkManager: NetworkRequesting
	let locationManager: LocationManaging
	let weatherAPIConfiguration: WeatherAPIConfiguration
	let spotifyAPIConfiguration: SpotifyAPIConfiguration
	let urlOpener: URLOpening

	private lazy var musicAppServiceInstance: MusicAppService = {
		SpotifyAppService(
			configuration: self.spotifyAPIConfiguration,
			networkManager: self.networkManager,
			authService: self.musicAuthServiceInstance
		)
	}()

	private lazy var artistImageServiceInstance: ArtistImageService = {
		SpotifyArtistImageService(
			configuration: self.spotifyAPIConfiguration,
			networkManager: self.networkManager,
			authService: self.musicAuthServiceInstance
		)
	}()

	private lazy var locationRepositoryInstance: LocationRepository = {
		LocationRepositoryImpl(locationManager: self.locationManager)
	}()

	private lazy var weatherCurationRepositoryInstance: WeatherCurationRepository = {
		WeatherCurationRepositoryImpl(
			networkManager: self.networkManager,
			configuration: self.weatherAPIConfiguration,
			musicAppPreferenceRepository: self.musicAppPreferenceRepositoryInstance
		)
	}()

	private lazy var trackRepositoryInstance: TrackRepository = {
		TrackRepositoryImpl(
			networkManager: self.networkManager
		)
	}()

	private lazy var chartRepositoryInstance: ChartRepository = {
		ChartRepositoryImpl(networkManager: self.networkManager)
	}()

	private lazy var modelContainer: ModelContainer = {
		do {
			return try ModelContainer(for: SDArchivedTrack.self)
		} catch {
			do {
				let config = ModelConfiguration(isStoredInMemoryOnly: true)
				return try ModelContainer(for: SDArchivedTrack.self, configurations: config)
			} catch {
				fatalError("Could not initialize ModelContainer even in memory: \(error)")
			}
		}
	}()

	private lazy var musicAppPreferenceRepositoryInstance: MusicAppPreferenceRepository = {
		MusicAppPreferenceRepositoryImpl(keyValueStorage: UserDefaultsStorageService.shared)
	}()

	private lazy var archiveRepositoryInstance: ArchiveRepository = {
		ArchiveRepositoryImpl(modelContainer: self.modelContainer)
	}()

	private lazy var playlistExportServiceInstance: PlaylistExportService = {
		SpotifyPlaylistExportService(networkManager: self.networkManager)
	}()

	private lazy var exportPlaylistUseCaseInstance: ExportPlaylistUseCase = {
		ExportPlaylistUseCaseImpl(
			playlistExportService: self.playlistExportServiceInstance,
			authService: self.musicAuthServiceInstance
		)
	}()

	private lazy var enrichTracksUseCaseInstance: EnrichTracksUseCase = {
		EnrichTracksUseCaseImpl(
			trackRepository: self.trackRepositoryInstance,
			musicAppService: self.musicAppServiceInstance
		)
	}()

	var archiveRepository: ArchiveRepository {
		self.archiveRepositoryInstance
	}

	var exportPlaylistUseCase: ExportPlaylistUseCase {
		self.exportPlaylistUseCaseInstance
	}

	var locationRepository: LocationRepository {
		self.locationRepositoryInstance
	}
	var weatherCurationRepository: WeatherCurationRepository {
		self.weatherCurationRepositoryInstance
	}
	var trackRepository: TrackRepository {
		self.trackRepositoryInstance
	}
	var chartRepository: ChartRepository {
		self.chartRepositoryInstance
	}
	var musicAppPreferenceRepository: MusicAppPreferenceRepository {
		self.musicAppPreferenceRepositoryInstance
	}
	var musicAppService: MusicAppService {
		self.musicAppServiceInstance
	}
	var artistImageService: ArtistImageService {
		self.artistImageServiceInstance
	}

	var fetchTrackDeepLinkUseCase: FetchTrackDeepLinkUseCase {
		FetchTrackDeepLinkUseCaseImpl(musicAppService: self.musicAppServiceInstance)
	}
	var fetchArtistDeepLinkUseCase: FetchArtistDeepLinkUseCase {
		FetchArtistDeepLinkUseCaseImpl(musicAppService: self.musicAppServiceInstance)
	}

	private lazy var musicAuthServiceInstance: MusicAuthService = {
		SpotifyAuthServiceImpl(
			networkManager: self.networkManager,
			keychainService: KeychainServiceImpl.shared,
			webAuthPresenter: UIKitWebAuthenticationPresenter(),
			keyValueStorage: UserDefaultsStorageService.shared
		)
	}()

	var getMusicAccessTokenUseCase: GetMusicAccessTokenUseCase {
		GetMusicAccessTokenUseCaseImpl(authService: self.musicAuthServiceInstance)
	}
	var authorizeMusicUseCase: AuthorizeMusicUseCase {
		AuthorizeMusicUseCaseImpl(authService: self.musicAuthServiceInstance)
	}
	var disconnectMusicUseCase: DisconnectMusicUseCase {
		DisconnectMusicUseCaseImpl(authService: self.musicAuthServiceInstance)
	}

	var fetchUserProfileUseCase: FetchUserProfileUseCase {
		FetchUserProfileUseCaseImpl(authService: self.musicAuthServiceInstance)
	}

	var fetchMusicForWeatherUseCase: any FetchMusicForWeatherUseCase {
		FetchMusicForWeatherUseCaseImpl(
			locationRepository: self.locationRepository,
			curationRepository: self.weatherCurationRepository
		)
	}

	var searchTracksUseCase: any SearchTracksUseCase {
		SearchTracksUseCaseImpl(
			trackRepository: self.trackRepository,
			musicAppService: self.musicAppService,
			enrichTracksUseCase: self.enrichTracksUseCaseInstance
		)
	}

	var fetchTracksByTagUseCase: any FetchTracksByTagUseCase {
		FetchTracksByTagUseCaseImpl(
			trackRepository: self.trackRepository,
			enrichTracksUseCase: self.enrichTracksUseCaseInstance
		)
	}

	var fetchSimilarTracksUseCase: any FetchSimilarTracksUseCase {
		FetchSimilarTracksUseCaseImpl(
			similarTracksRepository: SimilarTracksRepositoryImpl(
				networkManager: self.networkManager,
				musicAppPreferenceRepository: self.musicAppPreferenceRepositoryInstance
			)
		)
	}

	var fetchChartTopTracksUseCase: any FetchChartTopTracksUseCase {
		FetchChartTopTracksUseCaseImpl(
			chartRepository: self.chartRepository,
			enrichTracksUseCase: self.enrichTracksUseCaseInstance
		)
	}

	var fetchChartTopArtistsUseCase: any FetchChartTopArtistsUseCase {
		FetchChartTopArtistsUseCaseImpl(
			chartRepository: self.chartRepository,
			artistImageService: self.artistImageService
		)
	}

	init(
		networkManager: NetworkRequesting = NetworkManager.shared,
		locationManager: LocationManaging = CLLocationManager(),
		weatherAPIConfiguration: WeatherAPIConfiguration = DefaultWeatherAPIConfiguration(),
		spotifyAPIConfiguration: SpotifyAPIConfiguration = DefaultSpotifyAPIConfiguration(),
		urlOpener: URLOpening = ApplicationURLOpener()
	) {
		self.networkManager = networkManager
		self.locationManager = locationManager
		self.weatherAPIConfiguration = weatherAPIConfiguration
		self.spotifyAPIConfiguration = spotifyAPIConfiguration
		self.urlOpener = urlOpener
	}
}
