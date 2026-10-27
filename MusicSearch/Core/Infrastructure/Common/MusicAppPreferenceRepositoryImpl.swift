//
//  MusicAppPreferenceRepositoryImpl.swift
//  MusicSearch
//

import Foundation
import MSDomain
import MSUtil

public struct MusicAppPreferenceRepositoryImpl: MusicAppPreferenceRepository {
	static let storageKey = "musicApp.selected"

	private let keyValueStorage: KeyValueStorageService

	public init(keyValueStorage: KeyValueStorageService = UserDefaultsStorageService.shared) {
		self.keyValueStorage = keyValueStorage
	}

	public func current() -> MusicApp {
		guard let value = self.keyValueStorage.string(forKey: Self.storageKey),
			  let app = MusicApp(serverValue: value) else {
			return .default
		}
		return app
	}

	public func save(_ app: MusicApp) {
		self.keyValueStorage.set(app.serverValue, forKey: Self.storageKey)
	}
}
