/// 바꾼 체크리스트를 기기에 남긴다(ARC-022).
@MainActor
public protocol SaveChecklistUseCase {
    func execute(_ checklist: Checklist)
}

@MainActor
public final class SaveChecklistUseCaseImpl: SaveChecklistUseCase {
    private let preference: any ChecklistPreference

    public init(preference: any ChecklistPreference) {
        self.preference = preference
    }

    public func execute(_ checklist: Checklist) {
        preference.store(checklist)
    }
}
