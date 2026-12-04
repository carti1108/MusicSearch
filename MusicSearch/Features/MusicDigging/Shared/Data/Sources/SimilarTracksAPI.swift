//
//  SimilarTracksAPI.swift
//  MusicSearch
//

import Foundation
import MSDomain
import NetworkLayer

public protocol SimilarTracksAPIConfiguration: Sendable {
	var baseURL: String { get }
	var apiPath: String { get }
}

public struct DefaultSimilarTracksAPIConfiguration: SimilarTracksAPIConfiguration {
	public var baseURL: String {
		Bundle.main.object(forInfoDictionaryKey: "BFF_BASE_URL") as? String ?? ""
	}
	public var apiPath: String { "/api/v1/curation/similar" }

	public init() {}
}

struct SimilarTracksAPI: Requestable {
	let title: String
	let artist: String
	let app: MusicApp
	let baseURL: URL
	let path: String

	// 서버가 같은 시드를 캐시하므로(WTR-006) 클라이언트는 응답을 캐시하지 않는다.
	var cachePolicy: CachePolicy { .none }

	var method: HTTPMethod { .get }

	var task: RequestTask {
		.requestParameters(
			parameters: [
				"title": self.title,
				"artist": self.artist,
				"app": self.app.serverValue
			],
			encoding: URLQueryEncoder()
		)
	}
}
