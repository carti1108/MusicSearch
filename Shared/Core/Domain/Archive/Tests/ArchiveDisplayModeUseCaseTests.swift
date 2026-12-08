import SharedArchiveDomain
import SharedArchiveTesting
import Testing

/// 아카이브 홈 보기 방식(ARC-021).
@MainActor
struct ArchiveDisplayModeUseCaseTests {
    @Test func 저장값이없을때_불러오면_캐러셀인지() {
        // given
        let preference = StubArchiveDisplayPreference()

        // when
        let mode = FetchArchiveDisplayModeUseCaseImpl(preference: preference).execute()

        // then
        #expect(mode == .carousel)
    }

    @Test func 저장값이있을때_불러오면_그보기인지() {
        // given
        let preference = StubArchiveDisplayPreference(storedMode: .grid)

        // when
        let mode = FetchArchiveDisplayModeUseCaseImpl(preference: preference).execute()

        // then
        #expect(mode == .grid)
    }

    @Test func 보기를저장하면_저장소에남는지() {
        // given
        let preference = StubArchiveDisplayPreference()

        // when
        SaveArchiveDisplayModeUseCaseImpl(preference: preference).execute(.list)

        // then
        #expect(preference.storedMode == .list)
    }
}
