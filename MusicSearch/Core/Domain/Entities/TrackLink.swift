//
//  TrackLink.swift
//  MusicSearch
//

import Foundation

/// 서버가 고른 음악 앱 기준으로 만든 곡 링크 (SET-002, WTR-011)
public struct TrackLink: Equatable, Sendable, Hashable {
	public enum Kind: Equatable, Sendable, Hashable {
		/// 곡 화면
		case track
		/// 곡을 찾지 못해 그 앱의 검색 화면
		case search
	}

	public let url: URL
	public let kind: Kind

	public init(url: URL, kind: Kind) {
		self.url = url
		self.kind = kind
	}
}
