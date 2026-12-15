import Foundation
import IOSPlatform
import SharedArchiveDomain
import Testing

/// 내 체크리스트를 기기에 저장한다(ARC-022).
@MainActor
final class ChecklistPreferenceImplTests {
    private let suiteName = "ChecklistPreferenceImplTests.\(UUID().uuidString)"
    private let defaults: UserDefaults

    init() {
        defaults = UserDefaults(suiteName: suiteName)!
    }

    deinit {
        UserDefaults().removePersistentDomain(forName: suiteName)
    }

    @Test func 저장한목록이없으면_불러올때_nil인지() {
        // given / when
        let preference = ChecklistPreferenceImpl(defaults: defaults)

        // then
        #expect(preference.storedChecklist == nil)
    }

    @Test func 목록을저장하면_다시불러올때_ID와이름과순서가같은지() {
        // given
        let checklist = Checklist(items: [
            ChecklistItem(id: .untilEnd, name: "끝까지"),
            ChecklistItem(id: ChecklistItemID("x"), name: "팝적인 사운드"),
        ])

        // when
        ChecklistPreferenceImpl(defaults: defaults).store(checklist)

        // then
        #expect(ChecklistPreferenceImpl(defaults: defaults).storedChecklist == checklist)
    }

    @Test func 빈목록을저장하면_다시불러올때_빈목록인지() {
        // given / when
        ChecklistPreferenceImpl(defaults: defaults).store(Checklist(items: []))

        // then
        #expect(ChecklistPreferenceImpl(defaults: defaults).storedChecklist == Checklist(items: []))
    }

    @Test func 저장값을읽을수없으면_불러올때_nil인지() {
        // given
        defaults.set(Data("깨진 값".utf8), forKey: ChecklistPreferenceImpl.storageKey)

        // when
        let checklist = ChecklistPreferenceImpl(defaults: defaults).storedChecklist

        // then
        #expect(checklist == nil)
    }
}
