//
//  SettingsFeature.swift
//  MusicSearch
//
//  Created by Kiseok on 6/23/26.
//

import Foundation
import ComposableArchitecture
import MSDomain

@Reducer
public struct SettingsFeature {

	@ObservableState
	public struct State: Equatable {
		public enum SpotifyConnectionState: Equatable {
			case disconnected
			case connected(name: String, imageURL: URL?)
		}

		public var spotifyState: SpotifyConnectionState = .disconnected
		public var musicApp: MusicApp = .default

		public init() {}
	}

	public enum Action {
		case onAppear
		case loginTapped
		case disconnectTapped
		case musicAppSelected(MusicApp)

		case fetchProfileResponse(TaskResult<SpotifyUserProfile?>)
		case authResponse(TaskResult<Void>)
	}

	public struct SpotifyUserProfile: Equatable, Sendable {
		public let name: String
		public let imageURL: URL?
		public init(name: String, imageURL: URL?) {
			self.name = name
			self.imageURL = imageURL
		}
	}

	private let getMusicAccessTokenUseCase: GetMusicAccessTokenUseCase, authorizeMusicUseCase: AuthorizeMusicUseCase, disconnectMusicUseCase: DisconnectMusicUseCase
	private let fetchUserProfileUseCase: FetchUserProfileUseCase
	private let musicAppPreferenceRepository: MusicAppPreferenceRepository

	public init(
		getMusicAccessTokenUseCase: GetMusicAccessTokenUseCase, authorizeMusicUseCase: AuthorizeMusicUseCase, disconnectMusicUseCase: DisconnectMusicUseCase,
		fetchUserProfileUseCase: FetchUserProfileUseCase,
		musicAppPreferenceRepository: MusicAppPreferenceRepository
	) {
		self.getMusicAccessTokenUseCase = getMusicAccessTokenUseCase
        self.authorizeMusicUseCase = authorizeMusicUseCase
        self.disconnectMusicUseCase = disconnectMusicUseCase
		self.fetchUserProfileUseCase = fetchUserProfileUseCase
		self.musicAppPreferenceRepository = musicAppPreferenceRepository
	}

	public var body: some ReducerOf<Self> {
		Reduce { state, action in
			switch action {
			case .onAppear:
				state.musicApp = self.musicAppPreferenceRepository.current()
				return .run { [getMusicAccessTokenUseCase = self.getMusicAccessTokenUseCase, fetchUserProfileUseCase = self.fetchUserProfileUseCase] send in
					guard getMusicAccessTokenUseCase.execute() != nil else {
						await send(.fetchProfileResponse(.success(nil)))
						return
					}

					await send(.fetchProfileResponse(TaskResult {
						let result = try await fetchUserProfileUseCase.execute()
						return SpotifyUserProfile(name: result.name, imageURL: result.imageURL)
					}))
				}

			case .loginTapped:
				return .run { [authorizeMusicUseCase = self.authorizeMusicUseCase] send in
					await send(.authResponse(TaskResult {
						try await authorizeMusicUseCase.execute()
					}))
				}

			case .disconnectTapped:
				self.disconnectMusicUseCase.execute()
				state.spotifyState = .disconnected
				return .none

			case let .musicAppSelected(app):
				// SET-002: 기기에만 저장, 다음 추천 요청부터 반영
				self.musicAppPreferenceRepository.save(app)
				state.musicApp = app
				return .none

			case let .fetchProfileResponse(.success(profile)):
				if let profile = profile {
					state.spotifyState = .connected(name: profile.name, imageURL: profile.imageURL)
				} else {
					state.spotifyState = .disconnected
				}
				return .none

			case .fetchProfileResponse(.failure):
				state.spotifyState = .disconnected
				return .none

			case .authResponse(.success):
				return .send(.onAppear)

			case .authResponse(.failure):
				return .none
			}
		}
	}
}
