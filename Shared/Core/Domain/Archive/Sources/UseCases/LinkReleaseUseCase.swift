/// 기록과 연결한 외부 발매를 그 기록에 저장한다(DIG-006-E). 다음 디깅부터는 저장한 연결을 쓴다.
public protocol LinkReleaseUseCase: Sendable {
    /// 없는 기록이면 `ArchiveRepositoryError.itemNotFound`.
    func execute(_ link: ReleaseLink, recordID: ArchiveItemID) async throws
}

public struct LinkReleaseUseCaseImpl: LinkReleaseUseCase {
    private let repository: any ArchiveRepository

    public init(repository: any ArchiveRepository) {
        self.repository = repository
    }

    /// 화면이 들고 있던 기록이 아니라 저장된 최신 기록에 더한다. 그 사이 고친 값을 덮지 않는다.
    public func execute(_ link: ReleaseLink, recordID: ArchiveItemID) async throws {
        guard let item = try await repository.fetchItems().first(where: { $0.id == recordID }) else {
            throw ArchiveRepositoryError.itemNotFound(recordID)
        }
        try await repository.update(item.linked(to: link))
    }
}
