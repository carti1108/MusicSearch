@testable import IOSScreens
import SharedCommonDomain
import SharedFeatureSettingsInterface
import Testing

/// 설정 화면 글자(SET-001, SET-002, SET-003).
struct SettingsDisplayTests {
    @Test func 음악앱일때_이름은_스포티파이와애플뮤직인지() {
        #expect(SettingsDisplay.name(of: .spotify) == "Spotify")
        #expect(SettingsDisplay.name(of: .appleMusic) == "Apple Music")
    }

    @Test func 닉네임이있을때_계정줄은_닉네임과연결됨인지() {
        #expect(SettingsDisplay.accountTitle(.connected(name: "carti")) == "carti")
        #expect(SettingsDisplay.accountStatus(.connected(name: "carti")) == "연결됨")
    }

    @Test func 닉네임이없을때_계정줄은_연결됨만인지() {
        #expect(SettingsDisplay.accountTitle(.connected(name: nil)) == "연결됨")
        #expect(SettingsDisplay.accountStatus(.connected(name: nil)) == nil)
    }

    @Test func 화면모드일때_이름은_시스템설정과라이트와다크인지() {
        #expect(AppearanceMode.allCases.map(SettingsDisplay.name(of:)) == ["시스템 설정", "라이트", "다크"])
    }
}

