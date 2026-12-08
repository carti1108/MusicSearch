/// 고른 보기를 기기에 남긴다(ARC-021).
@MainActor
public protocol SaveArchiveDisplayModeUseCase {
    func execute(_ mode: ArchiveDisplayMode)
}

@MainActor
public final class SaveArchiveDisplayModeUseCaseImpl: SaveArchiveDisplayModeUseCase {
    private let preference: any ArchiveDisplayPreference

    public init(preference: any ArchiveDisplayPreference) {
        self.preference = preference
    }

    public func execute(_ mode: ArchiveDisplayMode) {
        preference.store(mode)
    }
}
