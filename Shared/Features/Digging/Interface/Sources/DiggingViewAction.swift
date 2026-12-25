import SharedSearchDomain

public enum DiggingViewAction: Equatable, Sendable {
    /// 발매를 찾지 못했을 때 다시 찾는다(DIG-006).
    case linkRetryTapped
    /// 발매 후보에서 하나를 골랐다(DIG-006-D).
    case releaseCandidateTapped(id: CatalogID)
    case clueTapped(DiggingClue)
    /// 고른 단서를 다시 불러온다.
    case clueRetryTapped
    /// 발매의 수록곡을 펼치거나 접는다. 커버를 넘기는 화면에서 옆 커버를 눌렀으면 그 커버를 가운데로 옮긴다.
    case releaseTapped(id: CatalogID)
    /// 커버를 넘겨 가운데 커버가 바뀌었다(MAP-002).
    case coverCentered(id: CatalogID)
    /// 불러오지 못한 수록곡을 다시 불러온다.
    case releaseRetryTapped(id: CatalogID)
    /// 30초 미리듣기를 시작하거나 멈춘다(COM-009).
    case previewTapped(trackID: CatalogID)
    case addToCrateTapped(trackID: CatalogID)
    case crateTapped
    /// 뒤로 가기.
    case closeTapped
}
