import SharedArchiveDomain

@MainActor
public protocol StatsListener: AnyObject {
    /// 아티스트를 눌렀다. 그 아티스트의 기록 목록(폴더 상세)을 시트로 연다(ARC-024).
    func didSelectArtistFolder(_ folder: FolderItem)
    /// 빈 상태의 [아카이브로 이동].
    func didTapGoToArchive()
}
