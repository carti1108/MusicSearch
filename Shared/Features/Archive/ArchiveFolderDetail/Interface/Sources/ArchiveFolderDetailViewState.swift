import SharedArchiveDomain

public struct ArchiveFolderDetailViewState: Equatable, Sendable {
    public var title: String
    /// 연도·월 폴더면 하위 폴더(ARC-007).
    public var folders: [FolderItem]?
    /// 주차·장르·별점 폴더면 항목 목록.
    public var items: [ArchiveItem]?
    public var export: ArchiveExportState
    public var alert: ArchiveFolderDetailAlert?

    public init(
        title: String,
        folders: [FolderItem]? = nil,
        items: [ArchiveItem]? = nil,
        export: ArchiveExportState = .idle,
        alert: ArchiveFolderDetailAlert? = nil
    ) {
        self.title = title
        self.folders = folders
        self.items = items
        self.export = export
        self.alert = alert
    }
}
