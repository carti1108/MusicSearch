import Foundation
import IOSPlatform
import SharedCommonDomain
import Testing
import UIKit

/// 화면 모드를 기기에 저장하고 창에 적용한다(SET-003).
@MainActor
final class AppearancePreferenceImplTests {
    private let suiteName = "AppearancePreferenceImplTests.\(UUID().uuidString)"
    private let defaults: UserDefaults
    private var applied: [UIUserInterfaceStyle] = []

    init() {
        defaults = UserDefaults(suiteName: suiteName)!
    }

    deinit {
        UserDefaults().removePersistentDomain(forName: suiteName)
    }

    private func makePreference() -> AppearancePreferenceImpl {
        AppearancePreferenceImpl(defaults: defaults) { [weak self] in self?.applied.append($0) }
    }

    @Test func 저장한값이없으면_불러올때_시스템설정인지() {
        // given / when
        let preference = makePreference()

        // then
        #expect(preference.mode == .system)
    }

    @Test func 모르는값이저장돼있을때_불러오면_시스템설정인지() {
        // given
        defaults.set("sepia", forKey: AppearancePreferenceImpl.storageKey)

        // when
        let preference = makePreference()

        // then
        #expect(preference.mode == .system)
    }

    @Test func 다크를골랐을때_다시만들면_다크를불러오는지() {
        // given
        makePreference().select(.dark)

        // when
        let preference = makePreference()

        // then
        #expect(preference.mode == .dark)
    }

    @Test func 라이트를고르면_창에라이트를적용하는지() {
        // given
        let preference = makePreference()

        // when
        preference.select(.light)

        // then
        #expect(applied == [.light])
    }

    @Test func 모드별로_창스타일이맞는지() {
        // when / then
        #expect(AppearanceMode.allCases.map(AppearancePreferenceImpl.interfaceStyle(for:)) == [.unspecified, .light, .dark])
    }
}
