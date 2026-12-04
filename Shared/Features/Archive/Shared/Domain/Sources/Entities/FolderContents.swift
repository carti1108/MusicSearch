/// 폴더를 열었을 때 내용. 하위 폴더 또는 항목 목록 중 하나다.
public struct FolderContents: Equatable, Sendable {
    public let folders: [FolderItem]?
    public let items: [ArchiveItem]?

    public init(folders: [FolderItem]? = nil, items: [ArchiveItem]? = nil) {
        self.folders = folders
        self.items = items
    }
}
