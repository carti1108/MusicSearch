/// 기록들에 쓴 태그를 많이 쓴 순으로 불러온다(ARC-017-A).
public protocol FetchArchiveTagsUseCase: Sendable {
    func execute() async throws -> [ArchiveTagCount]
}
