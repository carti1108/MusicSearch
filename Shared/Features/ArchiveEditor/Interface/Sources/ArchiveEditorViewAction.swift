import SharedArchiveDomain
import SharedCommonDomain

public enum ArchiveEditorViewAction: Equatable, Sendable {
    case appeared
    case closeTapped
    /// 곡·앨범 검색을 연다. 수정 모드에서는 무시한다(ARC-004).
    case searchTapped
    /// 사용자가 제스처로 검색 화면을 닫았다. 뷰는 화면을 이미 뺀 뒤에 보낸다.
    case searchDismissedByUser
    case titleChanged(String)
    case artistChanged(String)
    case memoChanged(String)
    case ratingChanged(Double)
    case progressionChanged(TrackProgression)
    case anchorChanged(Bool)
    case listenDateChanged(Timestamp)
    case releaseDateChanged(CivilDate?)
    case genreQueryChanged(String)
    case genreAdded(id: String)
    case genreRemoved(id: String)
    /// 앨범 하이라이트 곡을 넣거나 뺀다(ARC-019).
    case highlightToggled(title: String)
    case saveTapped
    case alertConfirmed
}
