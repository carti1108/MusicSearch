import SharedArchiveDomain
import SharedCommonDomain

public enum ArchiveEditorViewAction: Equatable, Sendable {
    case appeared
    /// ✕ 버튼이나 시트 쓸어내리기. 바뀐 내용이 있으면 닫지 않고 확인 창을 띄운다(ARC-020).
    case closeTapped
    /// 확인 창의 `변경 내용 버리기`.
    case discardConfirmed
    /// 확인 창의 `계속 편집`.
    case dismissConfirmationCancelled
    /// 수정 모드 시트 맨 아래 `기록 삭제`. 확인 창을 띄운다(ARC-004).
    case deleteTapped
    /// 확인 창의 `기록 삭제`.
    case deleteConfirmed
    /// 확인 창의 `취소`.
    case deleteCancelled
    case titleChanged(String)
    case artistChanged(String)
    case memoChanged(String)
    case ratingChanged(Double)
    /// 내 체크리스트 칩. 누르면 켜고 다시 누르면 끈다(ARC-022).
    case checkToggled(ChecklistItemID)
    case listenDateChanged(Timestamp)
    case releaseDateChanged(CivilDate?)
    case genreQueryChanged(String)
    case genreAdded(id: String)
    case genreRemoved(id: String)
    /// 태그 입력칸(ARC-017-A).
    case tagQueryChanged(String)
    /// 입력칸의 태그를 정규화해 단다.
    case tagSubmitted
    /// 추천 칩의 태그를 단다.
    case tagAdded(String)
    case tagRemoved(String)
    /// 앨범 하이라이트 곡을 넣거나 뺀다(ARC-019).
    case highlightToggled(title: String)
    /// 앨범 발매 형태를 고른다. 고른 형태를 다시 누르면 비운다(ARC-019).
    case releaseTypeTapped(ReleaseType)
    /// 샘플 원곡의 아티스트·곡 제목 칸(DIG-007).
    case sampleArtistChanged(String)
    case sampleTitleChanged(String)
    case saveTapped
    case alertConfirmed
    /// 취소 버튼이 있는 알럿(ARC-003-C 중복 안내)에서 취소.
    case alertCancelled
    /// 30초 미리듣기를 시작하거나 멈춘다(COM-009).
    case previewTapped
    /// 저장된 기록의 `여기서 디깅`(DIG-003-A). 바뀐 내용이 있으면 확인 창을 띄운다(ARC-020).
    case digTapped
    /// 디깅을 위해 띄운 확인 창에서 저장하거나 버리기로 했다.
    case digConfirmed(savesChanges: Bool)
}
