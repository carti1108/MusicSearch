import SharedArchiveDomain

public struct ArchiveFolderViewState: Equatable, Sendable {
    /// 탭별 최상위 스마트 폴더(ARC-006). 불러오기 전에는 nil.
    public var folders: SmartFolders?

    public init(folders: SmartFolders? = nil) {
        self.folders = folders
    }
}
