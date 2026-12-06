/// 기록을 저장한다. 새 기록은 새 ID로 추가하고(ARC-003), 수정 중인 기록은 같은 ID로 덮어쓴다(ARC-004).
/// 검증(`ArchiveItemDraft.validate()`)은 화면이 먼저 한다.
@MainActor
public protocol SaveArchiveItemUseCase: AnyObject {
    func execute(_ draft: ArchiveItemDraft) async throws -> ArchiveItem
}
