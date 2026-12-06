/// 아카이브 전체를 스마트 폴더(발매 연도·청취 연도·장르·별점)로 나눈다.
public protocol FetchSmartFoldersUseCase: Sendable {
    func execute() async throws -> SmartFolders
}
