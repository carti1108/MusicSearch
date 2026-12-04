import Testing
@testable import MSDomain

struct MusicAppTests {

	@Test("기본값은 Spotify다 (SET-002)")
	func defaultIsSpotify() {
		#expect(MusicApp.default == .spotify)
	}

	@Test("서버 요청 값은 spotify, apple-music이다", arguments: [
		(MusicApp.spotify, "spotify"),
		(MusicApp.appleMusic, "apple-music")
	])
	func serverValue(app: MusicApp, expected: String) {
		#expect(app.serverValue == expected)
	}

	@Test("서버 값으로 앱을 찾는다", arguments: MusicApp.allCases)
	func initFromServerValue(app: MusicApp) {
		#expect(MusicApp(serverValue: app.serverValue) == app)
	}

	@Test("모르는 서버 값은 nil이다", arguments: ["", "melon", "Spotify", "apple_music"])
	func unknownServerValueIsNil(value: String) {
		#expect(MusicApp(serverValue: value) == nil)
	}

	@Test("화면 이름은 Spotify, Apple Music이다")
	func displayName() {
		#expect(MusicApp.spotify.displayName == "Spotify")
		#expect(MusicApp.appleMusic.displayName == "Apple Music")
	}
}
