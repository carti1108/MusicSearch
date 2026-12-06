/// 아카이브 항목 하나를 지운다. 확인 없이 바로 지운다(ARC-005).
public protocol DeleteArchiveItemUseCase: Sendable {
    func execute(id: ArchiveItemID) async throws
}
