/// 내 체크리스트를 읽는다. 저장된 목록이 없으면 기본 항목 3개(ARC-022).
@MainActor
public protocol FetchChecklistUseCase {
    func execute() -> Checklist
}

@MainActor
public final class FetchChecklistUseCaseImpl: FetchChecklistUseCase {
    private let preference: any ChecklistPreference

    public init(preference: any ChecklistPreference) {
        self.preference = preference
    }

    public func execute() -> Checklist {
        preference.storedChecklist ?? .standard
    }
}
