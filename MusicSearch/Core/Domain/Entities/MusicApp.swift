//
//  MusicApp.swift
//  MusicSearch
//

import Foundation

/// 곡을 열 음악 앱 (SET-002). 서버의 `MusicApp` 목록과 같은 값을 쓴다.
public enum MusicApp: CaseIterable, Equatable, Sendable {
	case spotify
	case appleMusic

	public static let `default`: MusicApp = .spotify

	/// 추천 요청의 `app` 쿼리 파라미터 값
	public var serverValue: String {
		switch self {
		case .spotify: return "spotify"
		case .appleMusic: return "apple-music"
		}
	}

	public var displayName: String {
		switch self {
		case .spotify: return "Spotify"
		case .appleMusic: return "Apple Music"
		}
	}

	public init?(serverValue: String) {
		guard let app = Self.allCases.first(where: { $0.serverValue == serverValue }) else {
			return nil
		}
		self = app
	}
}
