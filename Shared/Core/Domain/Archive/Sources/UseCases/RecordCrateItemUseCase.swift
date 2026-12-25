/// 크레이트의 곡을 기록 시트에서 저장할 때 쓴다. 정식 기록으로 저장하고 크레이트에서 뺀다(DIG-004-C·F).
/// 기록 값은 `ArchiveItemDraft.fill(from: CrateItem)`으로 채운다. 이때 발견 경로도 기록으로 옮긴다(DIG-005-C).
@MainActor
public protocol RecordCrateItemUseCase: AnyObject {
    /// 저장하지 못하면(같은 기록이 있을 때의 `ArchiveSaveError.duplicate` 포함) 곡은 크레이트에 그대로 남는다.
    func execute(_ draft: ArchiveItemDraft, crateItemID: CrateItemID) async throws -> ArchiveItem
}

@MainActor
public final class RecordCrateItemUseCaseImpl: RecordCrateItemUseCase {
    private let saveArchiveItemUseCase: any SaveArchiveItemUseCase
    private let crateRepository: any CrateRepository

    public init(saveArchiveItemUseCase: any SaveArchiveItemUseCase, crateRepository: any CrateRepository) {
        self.saveArchiveItemUseCase = saveArchiveItemUseCase
        self.crateRepository = crateRepository
    }

    public func execute(_ draft: ArchiveItemDraft, crateItemID: CrateItemID) async throws -> ArchiveItem {
        let item = try await saveArchiveItemUseCase.execute(draft)
        // 기록은 이미 저장됐다. 여기서 오류를 던지면 화면이 저장 실패로 알리고, 다시 저장하면 중복이 된다.
        // 빼지 못한 곡은 크레이트에 "기록됨"으로 남아(DIG-004-I) 사용자가 직접 뺄 수 있다.
        try? await crateRepository.remove(id: crateItemID)
        return item
    }
}
