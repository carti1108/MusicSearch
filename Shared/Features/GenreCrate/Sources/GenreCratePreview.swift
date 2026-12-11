import SharedCommonDomain
import SharedCrateDomain
import SharedSearchDomain

/// 크레이트 화면의 미리듣기 주소 찾기와 재생기(COM-009). 찾은 주소는 화면이 열려 있는 동안 곡마다 기억한다.
@MainActor
final class GenreCratePreview {
    private let findPreviewURLUseCase: any FindPreviewURLUseCase
    private let player: any AudioPreviewPlayer
    /// 곡 ID → 찾은 주소. 주소가 없던 곡도 nil로 기억해 다시 찾지 않는다.
    private var urls: [String: String?] = [:]

    init(findPreviewURLUseCase: any FindPreviewURLUseCase, player: any AudioPreviewPlayer) {
        self.findPreviewURLUseCase = findPreviewURLUseCase
        self.player = player
    }

    func url(for track: CrateTrack) async -> String? {
        if let cached = urls[track.id] { return cached }
        let url = await findPreviewURLUseCase.execute(title: track.title, artist: track.artist)
        urls[track.id] = url
        return url
    }

    func play(url: String, track: CrateTrack) -> AsyncStream<AudioPreviewEvent> {
        player.play(url: url, info: AudioPreviewInfo(title: track.title, artist: track.artist, artworkURL: track.imageURL))
    }

    func stop() {
        player.stop()
    }
}
