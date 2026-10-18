//
//  WeatherError.swift
//  MusicSearch
//
//  Created by Kiseok on 12/5/25.
//

import MSDomain

import Foundation

public enum WeatherError: Error, Equatable {
	case locationPermissionDenied
	case locationFetchFailed
	case configurationError
	case networkError(String)
	case server(code: String, message: String)
	case unknown
}

extension WeatherError {
	/// 재시도로 해결될 수 있는 오류인지 여부. 요청 자체가 잘못된 400·404 계열은 재시도해도 같은 결과다 (WTR-007, COM-008).
	public var isRetryable: Bool {
		switch self {
		case .server(let code, _):
			return !["INVALID_REQUEST", "INVALID_COORDINATE", "NOT_FOUND"].contains(code)
		default:
			return true
		}
	}
}

extension WeatherError: LocalizedError {
	public var errorDescription: String? {
		switch self {
		case .locationPermissionDenied:
			return "위치 권한이 필요합니다. 설정에서 권한을 허용해 주세요."
		case .locationFetchFailed:
			return "현재 위치를 찾을 수 없습니다. GPS 설정을 확인해 주세요."
		case .configurationError:
			return "앱 설정에 오류가 있습니다. 다시 시작해 주세요"
		case .networkError(let message):
			return "날씨 정보를 불러오는데 실패했습니다. (\(message))"
		case .server(_, let message):
			return message
		case .unknown:
			return "알 수 없는 오류가 발생했습니다."
		}
	}
}
