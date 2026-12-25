/// 기록의 제목·아티스트·앨범으로 외부 발매를 찾는다(DIG-006-B).
@MainActor
public protocol FindReleaseUseCase: AnyObject {
    /// - Parameter albumTitle: 앨범 이름이 없는 기록이면 nil. 이때는 하나뿐이어도 후보로 돌려준다.
    func execute(title: String, artist: String, albumTitle: String?) async throws(MusicCatalogError) -> ReleaseMatch
}
