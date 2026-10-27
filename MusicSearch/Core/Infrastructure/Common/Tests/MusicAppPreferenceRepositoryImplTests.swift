import Testing
import MSDomain
import MSTesting
@testable import MSInfrastructure

struct MusicAppPreferenceRepositoryImplTests {

	@Test("저장한 적이 없으면 Spotify다 (SET-002)")
	func returnsDefaultWhenNothingSaved() {
		// Given
		let sut = MusicAppPreferenceRepositoryImpl(keyValueStorage: MockKeyValueStorageService())

		// When
		let app = sut.current()

		// Then
		#expect(app == .spotify)
	}

	@Test("저장한 앱을 읽는다", arguments: MusicApp.allCases)
	func returnsSavedApp(app: MusicApp) {
		// Given
		let sut = MusicAppPreferenceRepositoryImpl(keyValueStorage: MockKeyValueStorageService())

		// When
		sut.save(app)

		// Then
		#expect(sut.current() == app)
	}

	@Test("저장값은 서버 값 문자열이다")
	func savesServerValue() {
		// Given
		let storage = MockKeyValueStorageService()
		let sut = MusicAppPreferenceRepositoryImpl(keyValueStorage: storage)

		// When
		sut.save(.appleMusic)

		// Then
		#expect(storage.string(forKey: MusicAppPreferenceRepositoryImpl.storageKey) == "apple-music")
	}

	@Test("모르는 저장값은 Spotify로 본다")
	func unknownStoredValueFallsBackToDefault() {
		// Given
		let storage = MockKeyValueStorageService(
			storage: [MusicAppPreferenceRepositoryImpl.storageKey: "melon"]
		)
		let sut = MusicAppPreferenceRepositoryImpl(keyValueStorage: storage)

		// When
		let app = sut.current()

		// Then
		#expect(app == .spotify)
	}
}
