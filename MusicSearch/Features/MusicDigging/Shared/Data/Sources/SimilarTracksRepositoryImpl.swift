//
//  SimilarTracksRepositoryImpl.swift
//  MusicSearch
//

import Foundation
import NetworkLayer
import MSDomain
import MSInfrastructure
import MusicDiggingDomain

public struct SimilarTracksRepositoryImpl: SimilarTracksRepository {

	private let networkManager: NetworkRequesting
	private let configuration: SimilarTracksAPIConfiguration
	private let musicAppPreferenceRepository: MusicAppPreferenceRepository

	public init(
		networkManager: NetworkRequesting,
		configuration: SimilarTracksAPIConfiguration = DefaultSimilarTracksAPIConfiguration(),
		musicAppPreferenceRepository: MusicAppPreferenceRepository
	) {
		self.networkManager = networkManager
		self.configuration = configuration
		self.musicAppPreferenceRepository = musicAppPreferenceRepository
	}

	public func fetchSimilarTracks(to track: Track) async throws -> [Track] {
		let baseURL = try self.validatedBaseURL()
		let endpoint = SimilarTracksAPI(
			title: track.title,
			artist: track.artist,
			// SET-002: 설정을 바꾸면 다음 요청부터 반영되도록 요청마다 읽는다
			app: self.musicAppPreferenceRepository.current(),
			baseURL: baseURL,
			path: self.configuration.apiPath
		)
		do {
			let response: SimilarTracksResponseDTO = try await self.networkManager.perform(
				with: endpoint,
				as: SimilarTracksResponseDTO.self
			)
			return response.toDomain()
		} catch {
			throw Self.mapError(error)
		}
	}

	static func mapError(_ error: Error) -> Error {
		if error is CancellationError {
			return error
		}
		if case NetworkError.httpError(_, let data) = error,
		   let data,
		   let serverError = try? JSONDecoder().decode(ServerErrorDTO.self, from: data) {
			return SimilarTracksError.server(code: serverError.code, message: serverError.message)
		}
		return SimilarTracksError.networkError(error.localizedDescription)
	}

	private func validatedBaseURL() throws -> URL {
		guard let baseURL = URL(string: self.configuration.baseURL),
			  baseURL.scheme != nil,
			  baseURL.host != nil else {
			throw SimilarTracksError.configurationError
		}
		return baseURL
	}
}
