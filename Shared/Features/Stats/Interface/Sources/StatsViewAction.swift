public enum StatsViewAction: Equatable, Sendable {
    /// 탭이 보일 때마다 다시 센다.
    case appeared
    /// 1위 카드의 [이 아티스트 기록 보기] 또는 목록 줄. `key`는 `ArtistName.key`.
    case artistTapped(key: String)
    case goToArchiveTapped
}
