import SharedArchiveDomain
import SharedCommonDomain

public struct ArchiveFolderDetailViewState: Equatable, Sendable {
    public var title: String
    /// 연도·월 폴더면 하위 폴더(ARC-007).
    public var folders: [FolderItem]?
    /// 주차·장르·별점 폴더면 항목 목록.
    public var items: [ArchiveItem]?
    public var export: ArchiveExportState
    public var alert: ArchiveFolderDetailAlert?
    /// 공유할 글의 링크가 열 앱(ARC-011, SET-002).
    public var musicApp: MusicApp

    /// 목록 공유로 내보낼 글. 공유할 기록이 없으면 nil. 계정 연동과 상관없이 만든다(ARC-011).
    public var shareText: String? { items?.shareText(linkingTo: musicApp.listenService) }

    public init(
        title: String,
        folders: [FolderItem]? = nil,
        items: [ArchiveItem]? = nil,
        export: ArchiveExportState = .idle,
        alert: ArchiveFolderDetailAlert? = nil,
        musicApp: MusicApp = .spotify
    ) {
        self.title = title
        self.folders = folders
        self.items = items
        self.export = export
        self.alert = alert
        self.musicApp = musicApp
    }
}
