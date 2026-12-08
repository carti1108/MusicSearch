/// 아카이브 홈을 어떤 보기로 열지 정한다. 저장값이 없으면 캐러셀(ARC-021).
@MainActor
public protocol FetchArchiveDisplayModeUseCase {
    func execute() -> ArchiveDisplayMode
}

@MainActor
public final class FetchArchiveDisplayModeUseCaseImpl: FetchArchiveDisplayModeUseCase {
    private let preference: any ArchiveDisplayPreference

    public init(preference: any ArchiveDisplayPreference) {
        self.preference = preference
    }

    public func execute() -> ArchiveDisplayMode {
        preference.storedMode ?? .carousel
    }
}
