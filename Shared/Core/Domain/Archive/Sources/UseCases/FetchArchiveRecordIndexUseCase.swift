/// 저장된 기록으로 같은 기록 색인을 만든다(ARC-003). 검색·크레이트 하트가 이미 있는 기록을 가릴 때 쓴다.
@MainActor
public protocol FetchArchiveRecordIndexUseCase: AnyObject {
    func execute() async throws -> ArchiveRecordIndex
}

@MainActor
public final class FetchArchiveRecordIndexUseCaseImpl: FetchArchiveRecordIndexUseCase {
    private let repository: any ArchiveRepository

    public init(repository: any ArchiveRepository) {
        self.repository = repository
    }

    public func execute() async throws -> ArchiveRecordIndex {
        ArchiveRecordIndex(items: try await repository.fetchItems())
    }
}
