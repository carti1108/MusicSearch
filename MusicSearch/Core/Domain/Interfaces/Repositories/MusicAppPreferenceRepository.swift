//
//  MusicAppPreferenceRepository.swift
//  MusicSearch
//

import Foundation

/// 사용자가 고른 음악 앱. 기기에만 저장한다 (SET-002).
public protocol MusicAppPreferenceRepository: Sendable {
	func current() -> MusicApp
	func save(_ app: MusicApp)
}
