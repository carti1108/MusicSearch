import SharedArchiveDomain
import SharedArchiveTesting
import Testing

/// 내 체크리스트 읽기·저장(ARC-022).
@MainActor
struct ChecklistUseCaseTests {
    @Test func 저장된목록이없을때_불러오면_기본항목3개인지() {
        // given
        let preference = StubChecklistPreference()

        // when
        let checklist = FetchChecklistUseCaseImpl(preference: preference).execute()

        // then
        #expect(checklist == .standard)
    }

    @Test func 빈목록이저장돼있을때_불러오면_빈목록인지() {
        // given
        let preference = StubChecklistPreference(storedChecklist: Checklist(items: []))

        // when
        let checklist = FetchChecklistUseCaseImpl(preference: preference).execute()

        // then
        #expect(checklist.items.isEmpty)
    }

    @Test func 목록을저장하면_저장소에남는지() {
        // given
        let preference = StubChecklistPreference()
        let checklist = Checklist.standard.removing(.intro)

        // when
        SaveChecklistUseCaseImpl(preference: preference).execute(checklist)

        // then
        #expect(preference.storedChecklist == checklist)
    }
}
