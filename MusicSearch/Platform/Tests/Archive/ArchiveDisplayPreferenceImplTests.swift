import Foundation
import IOSPlatform
import SharedArchiveDomain
import Testing

/// 아카이브 홈 보기 방식을 기기에 저장한다(ARC-021).
@MainActor
final class ArchiveDisplayPreferenceImplTests {
    private let suiteName = "ArchiveDisplayPreferenceImplTests.\(UUID().uuidString)"
    private let defaults: UserDefaults

    init() {
        defaults = UserDefaults(suiteName: suiteName)!
    }

    deinit {
        UserDefaults().removePersistentDomain(forName: suiteName)
    }

    @Test func 저장한값이없으면_불러올때_nil인지() {
        // given / when
        let preference = ArchiveDisplayPreferenceImpl(defaults: defaults)

        // then
        #expect(preference.storedMode == nil)
    }

    @Test func 모르는값이저장돼있을때_불러오면_nil인지() {
        // given
        defaults.set("shelf", forKey: ArchiveDisplayPreferenceImpl.storageKey)

        // when
        let mode = ArchiveDisplayPreferenceImpl(defaults: defaults).storedMode

        // then
        #expect(mode == nil)
    }

    @Test func 앨범벽을저장했을때_새로만들어불러오면_앨범벽인지() {
        // given
        ArchiveDisplayPreferenceImpl(defaults: defaults).store(.grid)

        // when
        let mode = ArchiveDisplayPreferenceImpl(defaults: defaults).storedMode

        // then
        #expect(mode == .grid)
    }
}
