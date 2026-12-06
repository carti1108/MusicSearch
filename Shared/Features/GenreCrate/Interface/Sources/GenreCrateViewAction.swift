public enum GenreCrateViewAction: Equatable, Sendable {
    /// 처음 보일 때 한 번 불러온다.
    case appeared
    case closeTapped
    case retryTapped
    case archiveTrackTapped(id: String)
    case archiveAlbumTapped(id: String)
}
