import SharedArchiveDomain
import SharedArchiveTesting
import SharedCommonDomain
import Testing

/// 설정 탭에서 고르는 값: 음악 앱(SET-002), 화면 모드(SET-003).
@MainActor
struct SettingsUseCaseTests {
    @Test func 애플뮤직을골라뒀을때_음악앱을불러오면_애플뮤직인지() {
        // given
        let preference = StubMusicAppPreference(selectedApp: .appleMusic)

        // when
        let app = FetchSelectedMusicAppUseCaseImpl(preference: preference).execute()

        // then
        #expect(app == .appleMusic)
    }

    @Test func 스포티파이를골라뒀을때_애플뮤직을저장하면_기기설정이애플뮤직인지() {
        // given
        let preference = StubMusicAppPreference(selectedApp: .spotify)

        // when
        SaveSelectedMusicAppUseCaseImpl(preference: preference).execute(.appleMusic)

        // then
        #expect(preference.selectedApp == .appleMusic)
    }

    @Test func 다크를골라뒀을때_화면모드를불러오면_다크인지() {
        // given
        let preference = StubAppearancePreference(mode: .dark)

        // when
        let mode = FetchAppearanceModeUseCaseImpl(preference: preference).execute()

        // then
        #expect(mode == .dark)
    }

    @Test func 시스템설정을따를때_라이트를저장하면_기기설정이라이트인지() {
        // given
        let preference = StubAppearancePreference(mode: .system)

        // when
        SaveAppearanceModeUseCaseImpl(preference: preference).execute(.light)

        // then
        #expect(preference.mode == .light)
    }
}
