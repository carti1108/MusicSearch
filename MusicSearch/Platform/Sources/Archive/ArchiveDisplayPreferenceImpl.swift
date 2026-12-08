import Foundation
import SharedArchiveDomain

/// 아카이브 홈 보기 방식을 UserDefaults에 저장한다(ARC-021). 모르는 값은 저장값 없음으로 본다.
@MainActor
public final class ArchiveDisplayPreferenceImpl: ArchiveDisplayPreference {
    public static let storageKey = "archive.displayMode"

    private let defaults: UserDefaults

    public init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    public var storedMode: ArchiveDisplayMode? {
        defaults.string(forKey: Self.storageKey).flatMap(ArchiveDisplayMode.init(rawValue:))
    }

    public func store(_ mode: ArchiveDisplayMode) {
        defaults.set(mode.rawValue, forKey: Self.storageKey)
    }
}
