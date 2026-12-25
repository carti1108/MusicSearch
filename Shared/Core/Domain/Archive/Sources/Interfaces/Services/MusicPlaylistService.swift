/// 외부 음악 앱에 플레이리스트를 만들고 곡을 더한다(ARC-011). 플랫폼이 구현하고, 실패를 `ExportError`로 바꿔 던진다.
/// 곡 ID와 플레이리스트 ID는 그 음악 앱의 값이다. 무엇을 어떻게 나눠 보낼지는 `ExportPlaylistUseCase`가 정한다.
@MainActor
public protocol MusicPlaylistService: AnyObject {
    /// 새 플레이리스트를 만들고 ID를 돌려준다. 연결된 계정이 없으면 `.unauthenticated`를 던진다.
    func createPlaylist(named name: String) async throws(ExportError) -> String
    /// 제목과 아티스트로 곡을 찾는다. 결과가 없으면 nil이다.
    func findTrackID(title: String, artist: String) async throws(ExportError) -> String?
    func addTracks(_ trackIDs: [String], toPlaylist playlistID: String) async throws(ExportError)
}
