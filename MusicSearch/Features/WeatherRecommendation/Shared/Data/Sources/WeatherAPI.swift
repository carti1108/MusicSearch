//
//  WeatherAPI.swift
//  MusicSearch
//
//  Created by Kiseok on 1/23/26.
//


import Foundation
import MSDomain
import NetworkLayer

public protocol WeatherAPIConfiguration: Sendable {
	var baseURL: String { get }
	var apiPath: String { get }
}

public struct DefaultWeatherAPIConfiguration: WeatherAPIConfiguration {
	public var baseURL: String {
		Bundle.main.object(forInfoDictionaryKey: "BFF_BASE_URL") as? String ?? ""
	}
	public var apiPath: String { "/api/v1/curation/weather" }

	public init() {}
}

enum WeatherAPI {
	case fetchCuration(lat: Double, lon: Double, app: MusicApp, config: WeatherAPIConfiguration)
}

extension WeatherAPI: Requestable {
	// 서버가 같은 격자를 30분간 캐시하므로(WTR-006) 클라이언트는 응답을 캐시하지 않는다.
	var cachePolicy: CachePolicy {
		return .none
	}

	var baseURL: URL {
		switch self {
		case .fetchCuration(_, _, _, let config):
			return URL(string: config.baseURL)!
		}
	}

	var path: String {
		switch self {
		case .fetchCuration(_, _, _, let config):
			return config.apiPath
		}
	}

	var method: HTTPMethod {
		return .get
	}

	var headers: [HTTPHeader.Field: String]? {
		return nil
	}

	var task: RequestTask {
		switch self {
		case .fetchCuration(let lat, let lon, let app, _):
			return .requestParameters(
				parameters: [
					"lat": lat,
					"lon": lon,
					"app": app.serverValue
				],
				encoding: URLQueryEncoder()
			)
		}
	}
}
