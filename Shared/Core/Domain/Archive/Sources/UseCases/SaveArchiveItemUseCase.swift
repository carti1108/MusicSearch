/// 기록을 저장한다. 새 기록은 새 ID로 추가하고, 수정 중인 기록은 같은 ID로 덮어쓴다(ARC-004).
/// 다른 기록과 같은 기록이 되면 저장하지 않고 `ArchiveSaveError.duplicate`를 던진다(ARC-003-C).
/// 검증(`ArchiveItemDraft.validate()`)은 화면이 먼저 한다.
@MainActor
public protocol SaveArchiveItemUseCase: AnyObject {
    func execute(_ draft: ArchiveItemDraft) async throws -> ArchiveItem
}
