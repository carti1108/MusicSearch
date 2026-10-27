//
//  MockMusicAppPreferenceRepository.swift
//  MusicSearch
//

import Foundation
import MSDomain

public final class MockMusicAppPreferenceRepository: MusicAppPreferenceRepository, @unchecked Sendable {
	public var currentApp: MusicApp
	public private(set) var savedApps: [MusicApp] = []

	public init(currentApp: MusicApp = .default) {
		self.currentApp = currentApp
	}

	public func current() -> MusicApp {
		return self.currentApp
	}

	public func save(_ app: MusicApp) {
		self.savedApps.append(app)
		self.currentApp = app
	}
}
