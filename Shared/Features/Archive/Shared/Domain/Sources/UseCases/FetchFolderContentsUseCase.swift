/// 폴더 하나의 내용(하위 폴더 또는 항목 목록)을 돌려준다.
public protocol FetchFolderContentsUseCase: Sendable {
    func execute(folder: FolderType) async throws -> FolderContents
}
