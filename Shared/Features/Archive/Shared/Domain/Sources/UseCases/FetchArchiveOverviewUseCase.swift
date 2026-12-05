/// 아카이브 메인 목록과 대시보드 값을 불러온다(ARC-008).
public protocol FetchArchiveOverviewUseCase: Sendable {
    func execute() async throws -> ArchiveOverview
}
